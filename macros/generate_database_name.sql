{#-
    dbt's own database naming, but an empty target database stops the run here, with a clear
    message. dbt takes an empty variable (`LDS_REFERENCE_DATABASE=` in .env) as a value, and
    Snowflake then fails on `show objects in .<schema>` with a syntax error.
-#}
{% macro generate_database_name(custom_database_name=none, node=none) -%}
    {%- if not target.database -%}
        {{ exceptions.raise_compiler_error("LDS_REFERENCE_DATABASE is empty: set it in .env and load .env again (docs/configuration.md)") }}
    {%- endif -%}
    {{ default__generate_database_name(custom_database_name, node) }}
{%- endmacro %}
