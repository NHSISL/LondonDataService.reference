{#-
    The BNF's chapters, sections, paragraphs and subparagraphs, from NHSBSA's BNF codes
    (bnf__bnf_code_information): ETL01's dbo.BNF_Chapter, keyed by the code (docs/bnf.md).
    ETL01 also took names and links from NICE's BNF web pages; they are not in UKHFD.
-#}
with named as (
    {{ lds_reference.bnf_level(1, 'bnf_chapter_code', 'bnf_chapter') }}
    union all
    {{ lds_reference.bnf_level(2, 'bnf_section_code', 'bnf_section', '00') }}
    union all
    {{ lds_reference.bnf_level(3, 'bnf_paragraph_code', 'bnf_paragraph', '00') }}
    union all
    {{ lds_reference.bnf_level(4, 'bnf_subparagraph_code', 'bnf_subparagraph', '0') }}
),

levels as (
    select
        level_number,
        code,
        name,
        max(case when is_in_source then 1 else 0 end) over (partition by code) = 1 as is_in_source
    from named
    qualify row_number() over (
        partition by code
        order by row_count desc, latest_effective_from desc, name
    ) = 1
)

select
    child.code as chapter_code,
    -- As the BNF numbers it: each part without leading zeros, such as 4.7.1.1 for 0407011.
    {{ lds_reference.join_present('.', [
        "nullif(ltrim(substr(child.code, 1, 2), '0'), '')",
        "nullif(ltrim(substr(child.code, 3, 2), '0'), '')",
        "nullif(ltrim(substr(child.code, 5, 2), '0'), '')",
        "nullif(ltrim(substr(child.code, 7, 1), '0'), '')",
    ]) }} as chapter_number,
    child.name as chapter_name,
    {{ lds_reference.join_present(' > ', ['chapter.name', 'section.name', 'paragraph.name', 'child.name']) }} as chapter_path,
    child.level_number as chapter_depth,
    case child.level_number
        when 2 then chapter.code
        when 3 then section.code
        when 4 then paragraph.code
    end as parent_chapter_code,
    child.is_in_source
from levels as child
left join levels as chapter
    on child.level_number > 1 and chapter.code = left(child.code, 2)
left join levels as section
    on child.level_number > 2 and section.code = left(child.code, 4)
left join levels as paragraph
    on child.level_number > 3 and paragraph.code = left(child.code, 6)
