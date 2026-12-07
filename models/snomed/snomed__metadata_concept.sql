{#-
    The concepts SNOMED CT uses as modules, definition statuses and description types, with their
    fully specified names: ETL01's Meta.SnomedModule, Meta.SnomedDefinitionStatus and
    Meta.SnomedConceptType (from its ETL._Custom_Snomed), one table here with `kind`
    (docs/snomed.md#etl01s-snomed-tables).
-#}
with descriptions as (
    select id, module_id, concept_id, type_id, term, active, is_in_source, effective_from
    from {{ ref('snomed__descriptions') }}
    union all
    select id, module_id, concept_id, type_id, term, active, is_in_source, effective_from
    from {{ ref('snomed__text_definition') }}
),

used as (
    select distinct 'module' as kind, module_id as concept_id from descriptions
    union
    select distinct 'definition_status' as kind, definition_status_id as concept_id from {{ ref('snomed__concepts') }}
    union
    select distinct 'description_type' as kind, type_id as concept_id from descriptions
),

-- Active fully specified names (900000000000003001) still in UKHD's latest load; of several, the
-- latest, then the lowest id.
fully_specified_names as (
    select concept_id, term
    from descriptions
    where active and is_in_source and type_id = 900000000000003001
    qualify row_number() over (partition by concept_id order by effective_from desc, id) = 1
)

select
    used.kind,
    used.concept_id,
    fully_specified_names.term,
    left(replace(fully_specified_names.term, 'SNOMED CT ', ''), 50) as short_term
from used
inner join fully_specified_names
    on used.concept_id = fully_specified_names.concept_id
