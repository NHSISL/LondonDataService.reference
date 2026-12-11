{#-
    Each SNOMED CT description (the current version of each) with one language reference set it
    is in and its acceptability there: ETL01's Publish.Snomed_Description, keyed by the
    description id (docs/snomed.md#etl01s-snomed-tables).
-#}
with language_members as (
    select
        referenced_component_id as description_id,
        ref_set_id,
        acceptability_id
    from {{ ref('snomed__ref_set_language') }}
    -- An active membership still in UKHD's latest load first, then by reference set (as ETL01).
    qualify row_number() over (
        partition by referenced_component_id
        order by active and is_in_source desc, {{ lds_reference.snomed_language_ref_set_order('ref_set_id') }}
    ) = 1
)

select
    descriptions.id as description_id,
    descriptions.module_id,
    descriptions.concept_id,
    descriptions.term,
    descriptions.language_code,
    descriptions.type_id,
    descriptions.case_significance_id,
    language_members.ref_set_id,
    language_members.acceptability_id,
    descriptions.active as is_active,
    descriptions.is_in_source,
    descriptions.effective_from
from {{ ref('snomed__descriptions') }} as descriptions
left join language_members
    on descriptions.id = language_members.description_id
