{#-
    Helpers for the hand-written DM+D product models (models/dm_plus_d/, docs/dm-plus-d.md).
-#}

{#-
    One row for each value of `key` in a current DM+D model: as ETL01's
    `outer apply (select top (1) ... order by Effective_From desc)`, but deterministic. A row still
    in the source comes first, then the latest, then the lowest unique_column.
-#}
{% macro dm_plus_d_latest(relation, key) -%}
select *
from {{ relation }}
qualify row_number() over (
    partition by {{ key }}
    order by is_in_source desc, effective_from desc, unique_column
) = 1
{%- endmacro %}


{#-
    A DM+D BNF code as text: the share holds it as a number, losing its leading zeros, so it is
    padded back to 8 digits (as ETL01's `right('0000' + rtrim(BNF), 8)`).
-#}
{% macro dm_plus_d_bnf_code(column) -%}
lpad(cast(cast({{ column }} as bigint) as {{ dbt.type_string() }}), 8, '0')
{%- endmacro %}


{#-
    The 7-character BNF subparagraph code of an 8-digit DM+D BNF code: chapter, section and
    paragraph (2 digits each), then the subparagraph without its leading zero (ETL01 removed the
    7th character: `stuff(..., 7, 1, '')`). It is the code of bnf__chapter's subparagraph rows.
-#}
{% macro bnf_subparagraph_code(bnf_code) -%}
(left({{ bnf_code }}, 6) || substr({{ bnf_code }}, 8, 1))
{%- endmacro %}
