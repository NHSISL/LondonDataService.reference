{#- NHS Digital's SNOMED CT reporting model: SCT_RefSet_Lang (ETL01 NHSD_SnomedReportingModel). -#}
select
    id,
    {{ lds_reference.snomed_effective_time('source_file') }} as effective_time,
    active as is_active,
    module_id,
    ref_set_id,
    referenced_component_id,
    acceptability_id
from {{ ref('snomed__ref_set_language') }}
