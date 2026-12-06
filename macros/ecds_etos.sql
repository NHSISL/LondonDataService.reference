{#-
    ECDS Technical Output Specification models: docs/ecds-etos.md.

    ecds_etos_sheet(): the rows of one sheet of the latest specification (ecds_etos__code_set):
    the sheet whose name ends with the model's `config.meta.etos_sheet` (as ETL01's
    `Sheet_Name LIKE '%<sheet>'`), with the columns every sheet has and those its
    `config.meta.etos_columns` lists.
-#}
{% macro ecds_etos_sheet() -%}
    {%- set meta = model.config.meta if execute else {'etos_sheet': 'parsing'} -%}
    {%- set sheet = meta.get('etos_sheet') -%}
    {%- if not sheet -%}
        {{ exceptions.raise_compiler_error(model.name ~ ": set config.meta.etos_sheet to the end of the sheet's name") }}
    {%- endif -%}
select
    ecds_unique_id,
    refset_unique_id,
    snomed_code,
    snomed_uk_preferred_term,
    snomed_fully_specified_name,
    ecds_description,
    ecds_group1,
{%- for column in meta.get('etos_columns', []) %}
    {{ column }},
{%- endfor %}
    sort1,
    sort2,
    sort3,
    sort4,
    notes,
    valid_from,
    valid_to,
    is_active
from {{ ref('ecds_etos__code_set') }}
where upper(sheet_name) like '%{{ sheet | upper }}'
{%- endmacro %}
