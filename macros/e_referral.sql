{#-
    e-Referral (EBSX) models: docs/e-referral.md.

    e_referral_codified(): one code list from UKHD's EBSX03 codified fields, the list its model
    names in `config.meta.ebsx_usage` (as ETL01's `Publish.E-Referral_*` procedures split it).
-#}
{% macro e_referral_codified() -%}
    {%- set usage = model.config.meta.get('ebsx_usage') if execute else 'parsing' -%}
    {%- if not usage -%}
        {{ exceptions.raise_compiler_error(model.name ~ ": set config.meta.ebsx_usage to the EBSX03 `Usage` it presents") }}
    {%- endif -%}
select
    code,
    meaning,
    display,
    is_in_source,
    effective_from
from {{ ref('ebsx__ebsx03_codified_fields') }}
where usage = '{{ usage }}'
{%- endmacro %}


{#-
    split_list(relation, keys, column, as_column, delimiter): one row for each distinct item of
    a delimited list (`101|102`), with the row's key columns. Empty items are left out.
-#}
{% macro split_list(relation, keys, column, as_column, delimiter='|') -%}
    {{ return(adapter.dispatch('split_list', 'lds_reference')(relation, keys, column, as_column, delimiter)) }}
{%- endmacro %}


{% macro snowflake__split_list(relation, keys, column, as_column, delimiter) -%}
select distinct
{%- for key in keys %}
    listed.{{ key }},
{%- endfor %}
    trim(item.value) as {{ as_column }}
from {{ relation }} as listed,
    lateral split_to_table(listed.{{ column }}, '{{ delimiter }}') as item
where listed.{{ column }} is not null
    and trim(item.value) <> ''
{%- endmacro %}


{% macro default__split_list(relation, keys, column, as_column, delimiter) -%}
with items as (
    select
    {%- for key in keys %}
        {{ key }},
    {%- endfor %}
        unnest(string_split({{ column }}, '{{ delimiter }}')) as item
    from {{ relation }}
    where {{ column }} is not null
)

select distinct
{%- for key in keys %}
    {{ key }},
{%- endfor %}
    trim(item) as {{ as_column }}
from items
where trim(item) <> ''
{%- endmacro %}
