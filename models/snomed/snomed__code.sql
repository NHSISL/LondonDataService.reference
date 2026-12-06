{#-
    Every SNOMED CT id the current SNOMED tables use: components (concepts, descriptions,
    relationships) and the concepts they refer to (modules, types, statuses and so on). ETL01's
    Publish.Snomed_Code (its list of SNOMED ids, Snomed.Code), keyed by the id
    (docs/snomed.md#etl01s-snomed-tables).
-#}
with ids as (
select id as snomed_id from {{ ref('snomed__concepts') }}
union
select module_id as snomed_id from {{ ref('snomed__concepts') }}
union
select definition_status_id as snomed_id from {{ ref('snomed__concepts') }}
union
select id as snomed_id from {{ ref('snomed__descriptions') }}
union
select module_id as snomed_id from {{ ref('snomed__descriptions') }}
union
select concept_id as snomed_id from {{ ref('snomed__descriptions') }}
union
select type_id as snomed_id from {{ ref('snomed__descriptions') }}
union
select case_significance_id as snomed_id from {{ ref('snomed__descriptions') }}
union
select id as snomed_id from {{ ref('snomed__relationships') }}
union
select module_id as snomed_id from {{ ref('snomed__relationships') }}
union
select source_id as snomed_id from {{ ref('snomed__relationships') }}
union
select destination_id as snomed_id from {{ ref('snomed__relationships') }}
union
select type_id as snomed_id from {{ ref('snomed__relationships') }}
union
select characteristic_type_id as snomed_id from {{ ref('snomed__relationships') }}
union
select modifier_id as snomed_id from {{ ref('snomed__relationships') }}
union
select id as snomed_id from {{ ref('snomed__stated_relationship') }}
union
select module_id as snomed_id from {{ ref('snomed__stated_relationship') }}
union
select source_id as snomed_id from {{ ref('snomed__stated_relationship') }}
union
select destination_id as snomed_id from {{ ref('snomed__stated_relationship') }}
union
select type_id as snomed_id from {{ ref('snomed__stated_relationship') }}
union
select characteristic_type_id as snomed_id from {{ ref('snomed__stated_relationship') }}
union
select modifier_id as snomed_id from {{ ref('snomed__stated_relationship') }}
union
select id as snomed_id from {{ ref('snomed__text_definition') }}
union
select module_id as snomed_id from {{ ref('snomed__text_definition') }}
union
select concept_id as snomed_id from {{ ref('snomed__text_definition') }}
union
select type_id as snomed_id from {{ ref('snomed__text_definition') }}
union
select case_significance_id as snomed_id from {{ ref('snomed__text_definition') }}
)

select snomed_id
from ids
where snomed_id is not null
