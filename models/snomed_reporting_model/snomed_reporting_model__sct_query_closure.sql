{#-
    Each concept with everything below it, active and inactive, for finding a concept and its
    descendants in records coded with older releases: the transitive closure (active concepts)
    and NHS Digital's Query Table (inactive concepts, with every active ancestor), as NHS England
    advises using them together (docs/snomed.md#finding-inactive-descendants).
-#}
select
    super_type_id,
    sub_type_id,
    cast(null as {{ dbt.type_int() }}) as provenance,
    false as is_from_query_table
from {{ ref('snomed_reporting_model__sct_transitive_closure') }}

union all

-- Every row, as `sct_query`: UKHD flags few of this table's rows as in its latest load (18,432
-- of 42,781,136 in December 2026), so the flag doesn't say which pairs NHS Digital still publishes.
select
    super_type_id,
    sub_type_id,
    provenance,
    true as is_from_query_table
from {{ ref('snomed_reporting_model__sct_query') }}
