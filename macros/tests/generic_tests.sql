{#- Fails for each value of `columns` held by more than one row (nulls count as equal). -#}
{% test unique_key(model, columns) %}
select {{ columns | join(", ") }}, count(*) as row_count
from {{ model }}
group by {{ columns | join(", ") }}
having count(*) > 1
{% endtest %}


{#- History models: fails for each key without exactly one latest version. -#}
{% test one_latest_per_key(model, columns) %}
select {{ columns | join(", ") }}, sum(case when is_latest then 1 else 0 end) as latest_count
from {{ model }}
group by {{ columns | join(", ") }}
having sum(case when is_latest then 1 else 0 end) <> 1
{% endtest %}


{#-
  History models: fails for each version that is empty or backwards, that doesn't end where the
  key's next version starts, or that is last without being the latest.
-#}
{% test contiguous_periods(model, columns) %}
{%- set keys = columns | join(", ") %}
with ordered as (
    select
        {{ keys }},
        effective_from,
        effective_to,
        is_latest,
        lead(effective_from) over (partition by {{ keys }} order by effective_from nulls first) as next_from,
        row_number() over (partition by {{ keys }} order by effective_from desc nulls last) as from_last
    from {{ model }}
)
select *
from ordered
where (effective_from is not null and effective_to is not null and effective_from >= effective_to)
   or (next_from is not null and (effective_to is null or effective_to <> next_from))
   or (from_last = 1 and not is_latest)
{% endtest %}


{#-
  Fails for each of `columns` that holds a value in any row (text: anything but blanks), with the
  number of rows. The generator puts it, as a warning, on the UKHFD tables whose empty columns a
  schema layout leaves out (`drop_empty_columns`), so data arriving in one is noticed.
-#}
{% test columns_are_empty(model, columns) %}
{{ lds_reference.filled_columns(model, columns) }}
{% endtest %}


{#- One row per column of `columns` holding any value in `relation`: column_name, filled_rows. -#}
{% macro filled_columns(relation, columns) -%}
{%- for column in columns %}
select '{{ column }}' as column_name, count(*) as filled_rows
from {{ relation }}
where trim(cast({{ adapter.quote(column) }} as {{ dbt.type_string() }})) <> ''
having count(*) > 0
{%- if not loop.last %}
union all
{%- endif %}
{%- endfor %}
{%- endmacro %}
