{#-
    Table names (docs/design.md#names-in-snowflake).

    A model or seed named `<folder>__<name>` is the table `<name>`: its schema already says
    `<folder>`, so `organisation__edge` is `organisation.edge` and `lookups__hosted_provider` is
    `lookups.hosted_provider`. The model name keeps the folder, so refs stay unique. Generated
    models set their alias themselves (config/ukhd.yml `output_schema`); an alias a model sets is
    always used.

    dbt uses this macro only when lds.reference is the root project; a project that installs it
    as a package names tables its own way.
-#}
{% macro generate_alias_name(custom_alias_name=none, node=none) -%}
    {%- if custom_alias_name -%}
        {{ custom_alias_name | trim }}
    {%- elif node.version -%}
        {{ return(node.name ~ "_v" ~ (node.version | replace(".", "_"))) }}
    {%- elif node.fqn | length > 2 and node.name.startswith(node.fqn[1] ~ "__") -%}
        {{ node.name[(node.fqn[1] ~ "__") | length:] }}
    {%- else -%}
        {{ node.name }}
    {%- endif -%}
{%- endmacro %}
