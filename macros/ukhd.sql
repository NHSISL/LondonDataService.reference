{#-
  The two shapes every UKHD SCD table is presented in. The generator writes the calls
  (models/ukhd/); see docs/design.md for the rules.

  Arguments, as the generator passes them:
    relation        the source table (a UKHFD `dim_..._SCD` view)
    columns         [[source column, output column], ...]: the business columns, in order
    key             the business key's source columns
    in_source       the "still in the supplier's file" column (1/0), or none
    is_latest       the source's latest-version flag column
    effective_from  the source's version start column
    blank_as_null   source columns whose blank text (empty, or only spaces) is presented as null
-#}

{% macro ukhd_current(relation, columns, key, in_source, is_latest, effective_from, blank_as_null=[]) -%}
select
{%- for column in columns %}
    {{ lds_reference._ukhd_column(column[0], blank_as_null) }} as {{ column[1] }},
{%- endfor %}
{%- if in_source %}
    cast({{ adapter.quote(in_source) }} as boolean) as is_in_source,
{%- endif %}
    {{ lds_reference.open_start(adapter.quote(effective_from)) }} as effective_from
from {{ relation }}
where cast({{ adapter.quote(is_latest) }} as boolean)
{%- endmacro %}


{% macro ukhd_history(relation, columns, key, in_source, is_latest, effective_from, blank_as_null=[]) -%}
{%- set partition -%}
    partition by {% for k in key %}{{ adapter.quote(k) }}{{ ", " if not loop.last }}{% endfor %}
    order by {{ adapter.quote(effective_from) }} nulls first
{%- endset -%}
select
{%- for column in columns %}
    {{ lds_reference._ukhd_column(column[0], blank_as_null) }} as {{ column[1] }},
{%- endfor %}
{%- if in_source %}
    cast({{ adapter.quote(in_source) }} as boolean) as is_in_source,
{%- endif %}
    {{ lds_reference.open_start(adapter.quote(effective_from)) }} as effective_from,
    {{ lds_reference.open_end("lead(" ~ adapter.quote(effective_from) ~ ") over (" ~ partition ~ ")") }} as effective_to,
    cast({{ adapter.quote(is_latest) }} as boolean) as is_latest
from {{ relation }}
{%- endmacro %}


{#- A source column as presented: as it is, or null where blank_as_null lists it and it is blank. -#}
{% macro _ukhd_column(column, blank_as_null) -%}
    {%- if column in blank_as_null -%}
        case when trim({{ adapter.quote(column) }}) = '' then null else {{ adapter.quote(column) }} end
    {%- else -%}
        {{ adapter.quote(column) }}
    {%- endif -%}
{%- endmacro %}


{#- The start of an open period: the configured early date, or null if it is set to null. -#}
{% macro open_start(expression) -%}
    {{ lds_reference._open_date(expression, var("lds_reference_open_start", "1900-01-01")) }}
{%- endmacro %}


{#- The end of an open period: the configured late date, or null if it is set to null. -#}
{% macro open_end(expression) -%}
    {{ lds_reference._open_date(expression, var("lds_reference_open_end", "9999-12-31")) }}
{%- endmacro %}


{% macro _open_date(expression, value) -%}
    {%- if value is none -%}
        cast({{ expression }} as {{ dbt.type_timestamp() }})
    {%- else -%}
        coalesce(cast({{ expression }} as {{ dbt.type_timestamp() }}), cast('{{ value }}' as {{ dbt.type_timestamp() }}))
    {%- endif -%}
{%- endmacro %}
