{#- NHS Digital's SNOMED CT reporting model: SCT_Query (ETL01 NHSD_SnomedReportingModel). -#}
select
    super_type_id,
    sub_type_id,
    provenance
from {{ ref('snomed_history_aid__query_table_core_uk') }}
