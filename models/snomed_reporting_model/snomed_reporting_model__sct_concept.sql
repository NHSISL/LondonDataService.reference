{#- NHS Digital's SNOMED CT reporting model: SCT_Concept (ETL01 NHSD_SnomedReportingModel). -#}
select
    id,
    {{ lds_reference.snomed_effective_time('source_file') }} as effective_time,
    active as is_active,
    module_id,
    definition_status_id
from {{ ref('snomed__concepts') }}
