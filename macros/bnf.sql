{#-
    Helpers for the hand-written BNF models (models/bnf/, docs/bnf.md).
-#}

{#- Trimmed, with each run of white space made one space (ETL01's dbo.RemoveExcessWhitespace). -#}
{% macro collapse_whitespace(expression) -%}
    {{ return(adapter.dispatch('collapse_whitespace', 'lds_reference')(expression)) }}
{%- endmacro %}


{#- Snowflake's regexp_replace replaces every match. -#}
{% macro snowflake__collapse_whitespace(expression) -%}
regexp_replace(trim({{ expression }}), '[[:space:]]+', ' ')
{%- endmacro %}


{#- DuckDB's replaces the first match unless given the 'g' option. -#}
{% macro default__collapse_whitespace(expression) -%}
regexp_replace(trim({{ expression }}), '[[:space:]]+', ' ', 'g')
{%- endmacro %}


{#-
    The name of each code at one level of the BNF in bnf__bnf_code_information: the name most of
    its rows give (as ETL01), then the latest, then the first alphabetically. Codes named
    'DUMMY ...' are left out, and, where `placeholder_suffix` is given, codes ending in it (the
    level is absent, such as a section code ending '00').
-#}
{% macro bnf_level(level_number, code, name, placeholder_suffix=none) -%}
select
    {{ level_number }} as level_number,
    {{ code }} as code,
    {{ lds_reference.collapse_whitespace(name) }} as name,
    count(*) as row_count,
    max(effective_from) as latest_effective_from,
    max(case when is_in_source then 1 else 0 end) = 1 as is_in_source
from {{ ref('bnf__bnf_code_information') }}
where {{ code }} is not null
    and {{ name }} not like 'DUMMY %'
    {%- if placeholder_suffix %}
    and right({{ code }}, {{ placeholder_suffix | length }}) <> '{{ placeholder_suffix }}'
    {%- endif %}
group by {{ code }}, {{ lds_reference.collapse_whitespace(name) }}
{%- endmacro %}


{#-
    The parts that are not null, joined by `separator` (DuckDB's concat_ws skips nulls;
    Snowflake's returns null if any part is null).
-#}
{% macro join_present(separator, parts) -%}
    {{ return(adapter.dispatch('join_present', 'lds_reference')(separator, parts)) }}
{%- endmacro %}


{% macro snowflake__join_present(separator, parts) -%}
array_to_string(array_construct_compact({{ parts | join(', ') }}), '{{ separator }}')
{%- endmacro %}


{% macro default__join_present(separator, parts) -%}
concat_ws('{{ separator }}', {{ parts | join(', ') }})
{%- endmacro %}
