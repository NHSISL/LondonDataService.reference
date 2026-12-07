{#-
    Geography models: docs/geography.md.

    output_area_part(census_year, oa_type, boundaries, boundary_code, boundary_name, centroids,
    centroid_code, centroid_name): the areas of one type and census in an Ordnance Survey
    boundary table and its population-weighted centroid table, joined on the area's code (each
    may hold areas the other doesn't), as ETL01's Publish.dbo_OutputArea did. Column names are
    as the share has them; a name column of none means the table has none.
-#}
{% macro output_area_part(census_year, oa_type, boundaries, boundary_code, boundary_name, centroids, centroid_code, centroid_name) -%}
select
    {{ census_year }} as census_year,
    '{{ oa_type }}' as oa_type,
    coalesce(boundary.{{ adapter.quote(boundary_code) }}, centroid.{{ adapter.quote(centroid_code) }}) as oa_code,
    {%- set names = [] -%}
    {%- if boundary_name %}{% do names.append("boundary." ~ adapter.quote(boundary_name)) %}{% endif -%}
    {%- if centroid_name %}{% do names.append("centroid." ~ adapter.quote(centroid_name)) %}{% endif %}
    {%- if oa_type == 'O' %}
    {#- ETL01 named an output area by its code. #}
    coalesce(boundary.{{ adapter.quote(boundary_code) }}, centroid.{{ adapter.quote(centroid_code) }}) as oa_name,
    {%- elif names %}
    coalesce({{ names | join(', ') }}, cast(null as {{ dbt.type_string() }})) as oa_name,
    {%- else %}
    cast(null as {{ dbt.type_string() }}) as oa_name,
    {%- endif %}
    boundary.{{ adapter.quote(boundary_code) }} is not null as has_boundary,
    centroid.{{ adapter.quote(centroid_code) }} is not null as has_population_weighted_centroid
from {{ boundaries }} as boundary
full outer join {{ centroids }} as centroid
    on boundary.{{ adapter.quote(boundary_code) }} = centroid.{{ adapter.quote(centroid_code) }}
{%- endmacro %}
