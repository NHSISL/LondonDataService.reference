{#-
    A transitive closure is complete: for each pair (a, b) in it and each active IS-A
    relationship (b, c) in `relationships`, the pair (a, c) is in it too. Fails for each pair it
    is missing (the closure needs more steps: var `lds_reference_snomed_max_depth`).
-#}
{% test snomed_closure_is_complete(model, relationships) %}
with is_a as (
    {{ lds_reference.snomed_is_a(relationships) }}
)

select distinct
    closure.sub_type_id,
    is_a.super_type_id
from {{ model }} as closure
inner join is_a
    on closure.super_type_id = is_a.sub_type_id
left join {{ model }} as found
    on closure.sub_type_id = found.sub_type_id
    and is_a.super_type_id = found.super_type_id
where found.sub_type_id is null
{% endtest %}
