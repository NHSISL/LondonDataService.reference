{#-
    Schema names (docs/environments.md#schema-names).

    Every target uses a model's `+schema` as it is (`ukhd`, `organisation`, `lookups`): each
    engineer builds in their own database (a clone), so dev's names are the same as prod's.

    Engineers who share one database instead can opt in to prefixed schemas in dev: set
    LDS_REFERENCE_PREFIX_SCHEMAS=true (or var `lds_reference_prefix_schemas`) and schemas are
    `<target schema>_ukhd` (`dbt_<user>_ukhd`). Deployed targets (var
    `lds_reference_deployed_targets`) are never prefixed, whatever the setting.

    dbt uses this macro only when lds.reference is the root project; a project that installs it
    as a package names schemas its own way (integration_tests/ does).
-#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set opted_in = var('lds_reference_prefix_schemas', env_var('LDS_REFERENCE_PREFIX_SCHEMAS', 'false')) | string | lower in ['true', '1', 'yes'] -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- elif opted_in and target.name not in var('lds_reference_deployed_targets') -%}
        {{ target.schema }}_{{ custom_schema_name | trim }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
