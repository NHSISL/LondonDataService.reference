{#-
    Read codes version 2 and CTV3 (Read version 3) in one list, with each code's term, the BNF
    chapter Read v2 maps it to and its parent: ETL01's Publish.dbo_ReadCodes, keyed by the code,
    with the CTV3 hierarchy from UKHD's CV3_Hierarchy_SCD (ETL01 copied it to
    Staged.ReadCode_CTV3_Hierarchy first). docs/read-codes.md.
-#}
with ctv3_descriptions as (
    select
        rtrim(read_code, '.') as code,
        term_id
    from {{ ref('read_codes__cv3_description') }}
    where is_in_source and desc_type = 'P'
),

ctv3_terms as (
    select
        term_id,
        coalesce(nullif(term_198, ''), nullif(term_60, ''), nullif(term_30, '')) as term
    from {{ ref('read_codes__cv3_terms') }}
    where is_in_source
),

-- A CTV3 code's preferred term. Should a code have several, the lowest term id.
ctv3 as (
    select ctv3_descriptions.code, ctv3_terms.term
    from ctv3_descriptions
    inner join ctv3_terms
        on ctv3_descriptions.term_id = ctv3_terms.term_id
    qualify row_number() over (partition by ctv3_descriptions.code order by ctv3_descriptions.term_id) = 1
),

chapters as (
    select chapter_code, rpad(chapter_code, 7, '0') as padded_code
    from {{ ref('bnf__chapter') }}
),

-- Read v2's BNF codes are dd.dd.dd.dd: the 7-character BNF code is the digits without the
-- subparagraph's first (as ETL01), matched to a BNF chapter level padded with zeros.
read_v2_bnf as (
    select
        bnf_map.read_code,
        chapters.chapter_code
    from {{ ref('read_codes__cv2_bnf_map') }} as bnf_map
    inner join chapters
        on chapters.padded_code
            = substr(bnf_map.bnf_code, 1, 2) || substr(bnf_map.bnf_code, 4, 2)
            || substr(bnf_map.bnf_code, 7, 2) || substr(bnf_map.bnf_code, 11, 1)
    where length(bnf_map.bnf_code) = 11
        and substr(bnf_map.bnf_code, 3, 1) = '.'
        and substr(bnf_map.bnf_code, 6, 1) = '.'
        and substr(bnf_map.bnf_code, 9, 1) = '.'
),

-- Every current Read v2 code, as ETL01 (it didn't filter on In_Source_Data).
read_v2 as (
    select
        rtrim(cv2.read_code, '.') as code,
        coalesce(nullif(cv2.pref_term_198, ''), nullif(cv2.pref_term_60, ''), nullif(cv2.pref_term_30, '')) as term,
        read_v2_bnf.chapter_code as bnf_chapter_code,
        cv2.is_in_source
    from {{ ref('read_codes__cv2') }} as cv2
    left join read_v2_bnf
        on cv2.read_code = read_v2_bnf.read_code
),

-- Read v2's term wins where a code is in both.
codes as (
    select
        coalesce(read_v2.code, ctv3.code) as read_code,
        coalesce(read_v2.term, ctv3.term) as term,
        read_v2.code is not null as is_read_v2,
        ctv3.code is not null as is_ctv3,
        read_v2.bnf_chapter_code,
        ctv3.code is not null or coalesce(read_v2.is_in_source, false) as is_in_source
    from read_v2
    full outer join ctv3
        on read_v2.code = ctv3.code
),

hierarchy as (
    select
        rtrim(read_code, '.') as read_code,
        rtrim(parent_read_code, '.') as parent_read_code,
        try_cast(list_order as integer) as list_order,
        is_in_source,
        effective_from
    from {{ ref('read_codes__cv3_hierarchy') }}
),

-- A code's parents in the CTV3 hierarchy (rows still in the source) that are codes here, ranked
-- as ETL01 ranked them: the latest, then the first in list order, then the code without its last
-- character, then the lowest code. (ETL01 took the latest by UKHD's Created_Date, which the
-- generated models drop; here by effective_from.)
ranked_parents as (
    select
        hierarchy.read_code,
        hierarchy.parent_read_code,
        parents.is_ctv3 as is_parent_ctv3,
        row_number() over (
            partition by hierarchy.read_code
            order by
                hierarchy.effective_from desc,
                hierarchy.list_order,
                case when hierarchy.parent_read_code = left(hierarchy.read_code, length(hierarchy.read_code) - 1) then 0 else 1 end,
                hierarchy.parent_read_code
        ) as parent_rank
    from hierarchy
    inner join codes as parents
        on hierarchy.parent_read_code = parents.read_code
    where hierarchy.is_in_source
),

-- The first of them (ETL01's SK_ReadCodeParentID, for a code in the hierarchy).
hierarchy_parents as (
    select read_code, parent_read_code
    from ranked_parents
    where parent_rank = 1
),

-- The first of them that is a CTV3 code (ETL01's SK_ReadCodeParentID_CTV3).
ctv3_parents as (
    select read_code, parent_read_code
    from ranked_parents
    where is_parent_ctv3
    qualify row_number() over (partition by read_code order by parent_rank) = 1
),

in_hierarchy as (
    select distinct read_code from hierarchy
)

select
    codes.read_code,
    rpad(codes.read_code, 5, '.') as read_code_alt,
    codes.term,
    codes.is_read_v2,
    codes.is_ctv3,
    codes.bnf_chapter_code,
    -- A code not in the hierarchy: the code without its last character, where it is a code.
    case
        when in_hierarchy.read_code is not null then hierarchy_parents.parent_read_code
        else truncated_parents.read_code
    end as parent_read_code,
    -- A Read v2 code's parent: the code without its last character, where that is a Read v2 code
    -- (ETL01's SK_ReadCodeParentID_ReadV2).
    case when codes.is_read_v2 and truncated_parents.is_read_v2 then truncated_parents.read_code end as read_v2_parent_read_code,
    -- A CTV3 code's parent in the CTV3 hierarchy that is a CTV3 code.
    case when codes.is_ctv3 then ctv3_parents.parent_read_code end as ctv3_parent_read_code,
    codes.is_in_source
from codes
left join in_hierarchy
    on codes.read_code = in_hierarchy.read_code
left join hierarchy_parents
    on codes.read_code = hierarchy_parents.read_code
left join ctv3_parents
    on codes.read_code = ctv3_parents.read_code
left join codes as truncated_parents
    on length(codes.read_code) > 1
    and truncated_parents.read_code = left(codes.read_code, length(codes.read_code) - 1)
