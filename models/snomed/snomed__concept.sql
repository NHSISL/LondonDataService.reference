{#-
    Each SNOMED CT concept (the current version of each) with its preferred term and the
    preferred term of its definition status: ETL01's Publish.Snomed_Concept, keyed by the concept
    id (docs/snomed.md#etl01s-snomed-tables).
-#}
with preferred_terms as (
    select
        concept_id,
        description_id,
        term
    from {{ ref('snomed__description') }}
    -- Preferred (900000000000548007) synonyms (900000000000013009); of several, an active one
    -- still in UKHD's latest load, then by language reference set (as snomed__description), then
    -- the lowest id.
    where acceptability_id = 900000000000548007
        and type_id = 900000000000013009
    qualify row_number() over (
        partition by concept_id
        order by is_active and is_in_source desc, {{ lds_reference.snomed_language_ref_set_order('ref_set_id') }}, description_id
    ) = 1
)

select
    concepts.id as concept_id,
    concepts.module_id,
    preferred_terms.description_id as preferred_term_description_id,
    preferred_terms.term as preferred_term,
    concepts.definition_status_id,
    definition_status.term as definition_status,
    concepts.active as is_active,
    concepts.is_in_source,
    concepts.effective_from
from {{ ref('snomed__concepts') }} as concepts
left join preferred_terms
    on concepts.id = preferred_terms.concept_id
left join preferred_terms as definition_status
    on concepts.definition_status_id = definition_status.concept_id
