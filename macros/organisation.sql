{#-
  Helpers for the hand-written organisation models (models/organisation/), over ODS_API.
-#}

{#-
  ODS gives each role, relationship and organisation a legal and an operational period, as rows of
  a `*_Date` table. One row per `register_id` and `id_column`: both periods, then the start and end
  ETL01 used (legal where there is one, else operational).
-#}
{% macro ods_api_dates(relation, id_column) -%}
    select
        "register_id" as register_id,
        "{{ id_column }}" as {{ id_column | lower }},
        max(case when "DateType" = 'Legal' then "DateStart" end) as legal_start_date,
        max(case when "DateType" = 'Legal' then "DateEnd" end) as legal_end_date,
        max(case when "DateType" = 'Operational' then "DateStart" end) as operational_start_date,
        max(case when "DateType" = 'Operational' then "DateEnd" end) as operational_end_date
    from {{ relation }}
    group by "register_id", "{{ id_column }}"
{%- endmacro %}


{#-
  The first and last dates of the organisation tree's periods. They are the configured open-period
  dates, so the tree's open ends match the other models'; the tree needs real dates to narrow its
  paths, so 1900-01-01 and 9999-12-31 stand in where those are set to null.
-#}
{% macro tree_start() -%}
    {{ lds_reference._tree_date("lds_reference_open_start", "1900-01-01") }}
{%- endmacro %}


{% macro tree_end() -%}
    {{ lds_reference._tree_date("lds_reference_open_end", "9999-12-31") }}
{%- endmacro %}


{% macro _tree_date(name, fallback) -%}
    {%- set value = var(name, fallback) -%}
    cast('{{ fallback if value is none else value }}' as date)
{%- endmacro %}
