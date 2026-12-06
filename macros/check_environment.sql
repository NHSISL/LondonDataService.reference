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

        {#- dbt replaces a model's table by making it again: that needs the table's owner
            (checked), and USAGE and CREATE TABLE on its schema. A schema's owner has those;
            another role's grants may not be visible to this role, so a schema it doesn't own is
            a warning. A seed is reloaded with TRUNCATE and INSERT, which don't need its owner,
            so a seed it doesn't own is a warning too. A cloned database keeps its owners.
            An owner is an account role or a database role (`owner_role_type`); a database role
            is looked up by its bare name, in the current database (the target's). -#}
        {%- set build = {} -%}
        {%- for node in graph.nodes.values() if node.resource_type in ['model', 'seed'] and node.database | upper == database -%}
            {%- do build.setdefault(node.schema | upper, {}).update({node.alias | upper: node.resource_type}) -%}
        {%- endfor -%}
        {%- set in_session = {} -%}
        {%- set replaceable = [] -%}
        {%- for schema in run_query("show schemas in database " ~ database).rows if schema['name'] | upper in build -%}
            {%- set built = build[schema['name'] | upper] -%}
            {%- set objects = [schema] -%}
            {%- for table in run_query("show tables in schema " ~ database ~ "." ~ schema['name']).rows if table['name'] | upper in built -%}
                {%- do objects.append(table) -%}
            {%- endfor -%}
            {%- for object in objects -%}
                {%- set key = object['owner_role_type'] ~ ":" ~ object['owner'] -%}
                {%- if key not in in_session -%}
                    {%- if object['owner_role_type'] == 'DATABASE_ROLE' -%}
                        {%- set lookup = "select is_database_role_in_session('" ~ object['owner'].split('.')[-1] ~ "')" -%}
                    {%- else -%}
                        {%- set lookup = "select is_role_in_session('" ~ object['owner'] ~ "')" -%}
                    {%- endif -%}
                    {%- do in_session.update({key: run_query(lookup).rows[0][0]}) -%}
                {%- endif -%}
                {%- set owner = (object['owner_role_type'] | replace('_', ' ') | lower) ~ " " ~ object['owner'] -%}
                {%- if in_session[key] -%}
                    {%- if not loop.first -%}{%- do replaceable.append(object['name']) -%}{%- endif -%}
                {%- elif loop.first -%}
                    {{ log("  warning: schema " ~ database ~ "." ~ object['name'] ~ " is owned by " ~ owner ~ ", which " ~ session[1] ~ " doesn't have: the build needs USAGE and CREATE TABLE on it (not checked)", info=True) }}
                {%- elif built[object['name'] | upper] == 'seed' -%}
                    {{ log("  warning: seed " ~ database ~ "." ~ schema['name'] ~ "." ~ object['name'] ~ " is owned by " ~ owner ~ ", which " ~ session[1] ~ " doesn't have: the build reloads it with TRUNCATE and INSERT (not checked); --full-refresh, or a change to its columns, needs its owner", info=True) }}
                {%- else -%}
                    {%- do problems.append("table " ~ database ~ "." ~ schema['name'] ~ "." ~ object['name'] ~ " is owned by " ~ owner ~ ", which " ~ session[1] ~ " doesn't have, so dbt can't replace it (drop it for dbt to make again, or transfer its ownership: docs/environments.md)") -%}
                {%- endif -%}
            {%- endfor -%}
        {%- endfor -%}
        {%- if replaceable -%}
            {{ log("  ok: role " ~ session[1] ~ " can replace the " ~ replaceable | length ~ " tables the build makes that exist", info=True) }}
        {%- endif -%}

        {{ log("  the build uses " ~ build | length ~ " schemas in " ~ database ~ ": " ~ build.keys() | sort | join(", "), info=True) }}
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
