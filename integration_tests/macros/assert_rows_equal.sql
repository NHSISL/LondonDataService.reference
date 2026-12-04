{#-
  Fails with each row in one relation and not the other (both ways), naming which side.
  Stops with an error when the two don't have the same columns in the same order.
-#}
{% macro assert_rows_equal(actual, expected) %}
{%- if execute %}
    {%- set actual_columns = adapter.get_columns_in_relation(actual) | map(attribute="name") | map("lower") | list %}
    {%- set expected_columns = adapter.get_columns_in_relation(expected) | map(attribute="name") | map("lower") | list %}
    {%- if actual_columns != expected_columns %}
        {{ exceptions.raise_compiler_error(
            actual ~ " has columns " ~ actual_columns ~ ", expected " ~ expected_columns) }}
    {%- endif %}
    {%- set listed = expected_columns | join(", ") %}
{%- else %}
    {%- set listed = "*" %}
{%- endif %}
(select 'only in model' as side, {{ listed }} from {{ actual }}
 except
 select 'only in model' as side, {{ listed }} from {{ expected }})
union all
(select 'only expected' as side, {{ listed }} from {{ expected }}
 except
 select 'only expected' as side, {{ listed }} from {{ actual }})
{% endmacro %}
