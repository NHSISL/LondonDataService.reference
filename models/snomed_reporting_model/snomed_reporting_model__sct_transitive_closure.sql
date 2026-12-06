{#-
    NHS Digital's SNOMED CT reporting model: SCT_Transitive_Closure (ETL01
    NHSD_SnomedReportingModel): every concept with each of its ancestors, through active IS-A
    relationships. docs/snomed.md.
-#}
with is_a as (
    {{ lds_reference.snomed_is_a(ref('snomed__relationships')) }}
),

{{ lds_reference.snomed_transitive_closure('is_a') }}

select sub_type_id, super_type_id
from closure
{%- if var('lds_reference_snomed_closure_etl01_rows', true) %}
-- As ETL01 (open question Q21): the root, 138875005 |SNOMED CT Concept|, with super type -1,
-- and each top-level concept as its own super type.
union
select 138875005 as sub_type_id, -1 as super_type_id
union
select sub_type_id, sub_type_id as super_type_id
from is_a
where super_type_id = 138875005
{%- endif %}
