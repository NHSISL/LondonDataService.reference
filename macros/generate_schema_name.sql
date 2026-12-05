{#-
    Schema names per environment (docs/environments.md).

    In deployed targets (var `lds_reference_deployed_targets`: test, uat and prod) a model's
    `+schema` is used as it is, so every environment has the same schemas (`ukhd`, ...). In any
    other target (dev, or a consumer's own) it is prefixed with the target schema
    (`dbt_<user>_ukhd`), so engineers sharing a database don't overwrite each other.

    dbt uses this macro only when lds.reference is the root project; a project that installs it
    as a package names schemas its own way (integration_tests/ does).
-#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- elif target.name in var('lds_reference_deployed_targets') -%}
        {{ custom_schema_name | trim }}
    {%- else -%}
        {{ target.schema }}_{{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
