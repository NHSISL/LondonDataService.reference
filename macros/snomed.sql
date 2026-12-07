{#-
    SNOMED CT models: docs/snomed.md.

    snomed_effective_time(column): the release date in a SNOMED release file's name, which ends
    `_YYYYMMDD.txt` (`sct2_Concept_UKCLFull_GB1000000_20240410.txt`), as ETL01 read it
    (`LEFT(RIGHT(Source_File, 12), 8)`). Null if the name doesn't end that way.
-#}
{% macro snomed_effective_time(column) -%}
    {%- set digits = "right(" ~ column ~ ", 12)" -%}
    case
        when right({{ column }}, 4) = '.txt'
            then try_cast(substr({{ digits }}, 1, 4) || '-' || substr({{ digits }}, 5, 2) || '-' || substr({{ digits }}, 7, 2) as date)
    end
{%- endmacro %}


{#-
    snomed_is_a(relationships): the active IS-A relationships (`116680003 |Is a|`) in a
    relationships model (`snomed__relationships`), as (sub_type_id, super_type_id) pairs. A row
    no longer in UKHD's latest load is left out even if its last version was active: SNOMED no
    longer has it. Every relationship is still in `sct_relationship`.
-#}
{% macro snomed_is_a(relationships) -%}
select distinct
        source_id as sub_type_id,
        destination_id as super_type_id
    from {{ relationships }}
    where active
        and is_in_source
        and type_id = 116680003
{%- endmacro %}


{#-
    snomed_transitive_closure(is_a): every (sub_type_id, super_type_id) pair joined by a chain of
    IS-A relationships in `is_a` (a relation with those two columns, one row per relationship).
    Built a step at a time, each step the distinct pairs one relationship further than the last,
    to var `lds_reference_snomed_max_depth` steps: SNOMED's hierarchy is acyclic and its longest
    chain is far shorter. The model's test `snomed_closure_is_complete` fails if it is not.
-#}
{% macro snomed_transitive_closure(is_a) -%}
    {%- set setting = var('lds_reference_snomed_max_depth', 40) -%}
    {#- `int` makes text that is not a number 0, and cuts 2.5 to 2: comparing with `float` refuses
        those. -#}
    {%- set depth = setting | int -%}
    {%- if depth < 1 or depth != setting | float -%}
        {{ exceptions.raise_compiler_error("var lds_reference_snomed_max_depth must be a whole number of at least 1 (got " ~ setting ~ "); see docs/configuration.md") }}
    {%- endif -%}
step_1 as (
    select sub_type_id, super_type_id
    from {{ is_a }}
),
{%- for step in range(2, depth + 1) %}

step_{{ step }} as (
    select distinct
        shorter.sub_type_id,
        is_a.super_type_id
    from step_{{ step - 1 }} as shorter
    inner join {{ is_a }} as is_a
        on shorter.super_type_id = is_a.sub_type_id
),
{%- endfor %}

closure as (
{%- for step in range(1, depth + 1) %}
    select sub_type_id, super_type_id from step_{{ step }}
    {%- if not loop.last %}
    union
    {%- endif %}
{%- endfor %}
)
{%- endmacro %}


{#-
    The order ETL01 (Publish.Snomed_Description) chose a description's language reference set
    in: DM+D, the UK clinical and pharmacy sets, then British and American English, then any
    other by its id.
-#}
{% macro snomed_language_ref_set_order(ref_set_id) -%}
case {{ ref_set_id }}
        when 999000671000001103 then 1
        when 999001261000000100 then 2
        when 999000691000001104 then 3
        when 900000000000508004 then 10
        when 900000000000509007 then 20
        else 100
    end,
    {{ ref_set_id }}
{%- endmacro %}
