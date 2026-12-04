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
