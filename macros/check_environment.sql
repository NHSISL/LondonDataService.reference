{#-
    dbt run-operation check_environment [--target <target>]

    Checks, without changing anything, that the target's role can build lds.reference: the
    warehouse and database it uses, the READER and WRITER database roles that
    scripts/snowflake-setup.sh makes, and the UKHFD share. Lists every problem it finds, then
    fails if there were any. scripts/deploy.sh runs it before deployed builds.
    See docs/environments.md.
-#}
{% macro check_environment() %}
    {%- if target.type != 'snowflake' -%}
        {{ exceptions.raise_compiler_error("check_environment checks a Snowflake target; " ~ target.name ~ " is " ~ target.type) }}
    {%- endif -%}

    {%- set problems = [] -%}
    {%- set database = target.database | upper -%}
    {%- set ukhfd = (var('ukhfd_database', env_var('LDS_REFERENCE_UKHFD_DATABASE', '') or 'UKHFD')) | upper -%}

    {%- set session = run_query(
        "select current_user(), current_role(), current_warehouse(), current_database()"
    ).rows[0] -%}
    {{ log("check_environment: target " ~ target.name ~ ", user " ~ session[0] ~ ", role " ~ session[1], info=True) }}

    {#- A warehouse or database the role can't use is left unset, not an error. -#}
    {%- if session[2] is none -%}
        {%- do problems.append("can't use warehouse " ~ target.warehouse ~ ": it doesn't exist, or role " ~ session[1] ~ " has no USAGE on it") -%}
    {%- else -%}
        {{ log("  ok: warehouse " ~ session[2], info=True) }}
    {%- endif -%}

    {%- if session[3] is none -%}
        {%- do problems.append("can't use database " ~ database ~ ": it doesn't exist, or role " ~ session[1] ~ " has no USAGE on it (scripts/snowflake-setup.sh)") -%}
    {%- else -%}
        {{ log("  ok: database " ~ session[3], info=True) }}

        {%- set roles = run_query("show database roles in database " ~ database).rows | map(attribute='name') | map('upper') | list -%}
        {%- set missing = ['READER', 'WRITER'] | reject('in', roles) | list -%}
        {%- if missing -%}
            {%- do problems.append("database " ~ database ~ " has no database role " ~ missing | join(' or ') ~ " (scripts/snowflake-setup.sh)") -%}
        {%- else -%}
            {#- The function takes the bare name and looks in the current database (the target's):
                given the qualified name it answers FALSE even when the role has it. -#}
            {%- set has_writer = run_query("select is_database_role_in_session('WRITER')").rows[0][0] -%}
            {%- if has_writer -%}
                {{ log("  ok: role " ~ session[1] ~ " has " ~ database ~ ".WRITER", info=True) }}
            {%- else -%}
                {%- do problems.append("role " ~ session[1] ~ " doesn't have " ~ database ~ ".WRITER, so it can't create schemas (GRANT DATABASE ROLE " ~ database ~ ".WRITER TO ROLE " ~ session[1] ~ ")") -%}
            {%- endif -%}
        {%- endif -%}

        {#- dbt replaces a table by recreating it, which needs the schema's owner (and the table's).
            A cloned database keeps its schemas' owners, so a clone of someone else's can pass the
            checks above and still fail to build. -#}
        {%- set build_schemas = [] -%}
        {%- for node in graph.nodes.values() if node.resource_type in ['model', 'seed'] and node.database | upper == database -%}
            {%- do build_schemas.append(node.schema | upper) -%}
        {%- endfor -%}
        {%- set owned = [] -%}
        {%- for schema in run_query("show schemas in database " ~ database).rows if schema['name'] | upper in build_schemas -%}
            {%- if run_query("select is_role_in_session('" ~ schema['owner'] ~ "')").rows[0][0] -%}
                {%- do owned.append(schema['name']) -%}
            {%- else -%}
                {%- do problems.append("schema " ~ database ~ "." ~ schema['name'] ~ " is owned by role " ~ schema['owner'] ~ ", which " ~ session[1] ~ " doesn't have, so dbt can't replace its tables (drop the schema for dbt to make again, or transfer its ownership and its tables': docs/environments.md)") -%}
            {%- endif -%}
        {%- endfor -%}
        {%- if owned -%}
            {{ log("  ok: the " ~ owned | length ~ " schemas the build uses that exist are owned by roles " ~ session[1] ~ " has", info=True) }}
        {%- endif -%}

        {{ log("  models build in schemas such as " ~ database ~ "." ~ generate_schema_name('ukhd', none) | upper, info=True) }}
    {%- endif -%}

    {#- SHOW lists only databases the role can see, so a share it can't read is just missing. -#}
    {%- if run_query("show databases like '" ~ ukhfd ~ "'").rows | length == 0 -%}
        {%- do problems.append("can't see the UKHFD share as database " ~ ukhfd ~ ": mount it, or GRANT IMPORTED PRIVILEGES ON DATABASE " ~ ukhfd ~ " TO ROLE " ~ session[1] ~ " (or set LDS_REFERENCE_UKHFD_DATABASE)") -%}
    {%- else -%}
        {%- set schemas = run_query("show schemas in database " ~ ukhfd).rows | map(attribute='name') | map('upper') | list -%}
        {%- if 'RELEASE_DETAILS' in schemas -%}
            {{ log("  ok: UKHFD share " ~ ukhfd ~ " (" ~ schemas | length ~ " schemas)", info=True) }}
        {%- else -%}
            {%- do problems.append("database " ~ ukhfd ~ " has no Release_Details schema: is it the UKHFD share?") -%}
        {%- endif -%}
    {%- endif -%}

    {%- if problems -%}
        {{ exceptions.raise_compiler_error("check_environment found " ~ problems | length ~ " problem(s):\n  - " ~ problems | join("\n  - ")) }}
    {%- endif -%}
    {{ log("check_environment: ready to build", info=True) }}
{% endmacro %}
