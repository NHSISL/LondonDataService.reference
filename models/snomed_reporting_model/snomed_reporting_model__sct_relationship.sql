{#- NHS Digital's SNOMED CT reporting model: SCT_Relationship (ETL01 NHSD_SnomedReportingModel). -#}
select
    id,
    {{ lds_reference.snomed_effective_time('source_file') }} as effective_time,
    active as is_active,
    module_id,
    source_id,
    destination_id,
    relationship_group,
    type_id,
    characteristic_type_id,
    modifier_id
from {{ ref('snomed__relationships') }}
