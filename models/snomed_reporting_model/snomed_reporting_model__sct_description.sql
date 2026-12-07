{#-
    NHS Digital's SNOMED CT reporting model: SCT_Description (ETL01 NHSD_SnomedReportingModel),
    with each description's type in the UK clinical and pharmacy language reference sets.
-#}
with language as (
    select
        referenced_component_id,
        acceptability_id
    from {{ ref('snomed__ref_set_language') }}
    -- Active memberships still in UKHD's latest load: a row it no longer loads keeps its last
    -- (perhaps active) values.
    where active
        and is_in_source
        and ref_set_id in (
            999001261000000100,  -- UK clinical language reference set
            999000691000001104   -- UK pharmacy language reference set
        )
)

select
    description.id,
    {{ lds_reference.snomed_effective_time('description.source_file') }} as effective_time,
    description.active as is_active,
    description.module_id,
    description.concept_id,
    description.language_code,
    description.type_id,
    description.term,
    description.case_significance_id,
    case
        -- 900000000000548007 |Preferred|, 900000000000549004 |Acceptable|
        when language.acceptability_id = 900000000000548007
            and description.type_id = 900000000000003001  -- |Fully specified name|
            then 'F'
        when language.acceptability_id = 900000000000548007
            and description.type_id = 900000000000013009  -- |Synonym|
            then 'P'
        when language.acceptability_id = 900000000000549004
            and description.type_id = 900000000000013009
            then 'S'
    end as description_type
from {{ ref('snomed__descriptions') }} as description
left join language
    on description.id = language.referenced_component_id
