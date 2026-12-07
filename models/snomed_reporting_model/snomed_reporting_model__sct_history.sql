{#- NHS Digital's SNOMED CT reporting model: SCT_History (ETL01 NHSD_SnomedReportingModel). -#}
select
    old_concept_id,
    old_concept_status,
    new_concept_id,
    new_concept_status,
    path,
    cast(is_ambiguous as boolean) as is_ambiguous,
    iterations,
    old_concept_fully_specified_name,
    old_concept_fully_specified_name_tag_count,
    new_concept_fully_specified_name,
    new_concept_fully_specified_name_status,
    tlh_identical_flag as is_top_level_hierarchy_identical,
    fully_specified_name_tagless_identical_flag as is_fully_specified_name_tagless_identical,
    fully_specified_name_tag_identical_flag as is_fully_specified_name_tag_identical
from {{ ref('snomed_history_aid__history_substitution_table_concepts') }}
