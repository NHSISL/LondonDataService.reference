{#-
    Census output areas (O), lower layer (L) and middle layer (M) super output areas for 2001,
    2011 and 2021, from the Ordnance Survey boundary and centroid tables, with the House of
    Commons Library's names for MSOAs (ETL01 dbo.OutputArea, without geometry): docs/geography.md.
-#}
{%- set os = 'ukhd__ordnance_survey' -%}
{%- set parts = [
    (2001, 'O', 'dim_OAs_December_2001_Boundaries_EW_BFE', 'OA01CD', none, 'dim_OAs_December_2001_Population_Weighted_Centroids', 'oa01cd', none),
    (2011, 'O', 'dim_OAs_December_2011_Boundaries_EW_BFE', 'OA11CD', none, 'dim_OAs_December_2011_Population_Weighted_Centroids', 'OA11CD', none),
    (2021, 'O', 'dim_OAs_December_2021_Boundaries_EW_BFE', 'OA21CD', none, 'dim_OAs_December_2021_Population_Weighted_Centroids', 'OA21CD', none),
    (2001, 'L', 'dim_LSOA_FEB_2004', 'Code', 'Name', 'dim_LSOAs_December_2001_Population_Weighted_Centroids', 'lsoa01cd', 'lsoa01nm'),
    (2011, 'L', 'dim_LSOA_2011', 'LSOA11CD', 'LSOA11NM', 'dim_LSOAs_December_2011_Population_Weighted_Centroids', 'lsoa11cd', 'lsoa11nm'),
    (2021, 'L', 'dim_LSOA_DEC_2021_EW_BFE', 'LSOA21CD', 'LSOA21NM', 'dim_LSOAs_December_2021_Population_Weighted_Centroids', 'LSOA21CD', none),
    (2001, 'M', 'dim_MSOA_AUG_2004', 'Code', 'Name', 'dim_MSOAs_December_2001_Population_Weighted_Centroids', 'msoa01cd', 'msoa01nm'),
    (2011, 'M', 'dim_MSOA_2011', 'MSOA11CD', 'MSOA11NM', 'dim_MSOAs_December_2011_Population_Weighted_Centroids', 'msoa11cd', 'msoa11nm'),
    (2021, 'M', 'dim_MSOA_DEC_2021_EW_BFE', 'MSOA21CD', 'MSOA21NM', 'dim_MSOAs_December_2021_Population_Weighted_Centroids', 'MSOA21CD', none),
] -%}
with
{%- for year, oa_type, boundaries, b_code, b_name, centroids, c_code, c_name in parts %}
{{ 'oa' if oa_type == 'O' else oa_type | lower ~ 'soa' }}_{{ year }} as (
    {{ lds_reference.output_area_part(year, oa_type, source(os, boundaries), b_code, b_name, source(os, centroids), c_code, c_name) | indent(4) }}
),
{% endfor %}
areas as (
{%- for year, oa_type, _, _, _, _, _, _ in parts %}
    select * from {{ 'oa' if oa_type == 'O' else oa_type | lower ~ 'soa' }}_{{ year }}
    {%- if not loop.last %}
    union all
    {%- endif %}
{%- endfor %}
)

select
    areas.census_year,
    areas.oa_type,
    areas.oa_code,
    areas.oa_name,
    msoa_name.msoa_hcl_name,
    msoa_name.msoa_hcl_name_welsh,
    areas.has_boundary,
    areas.has_population_weighted_centroid
from areas
left join {{ ref('msoa_names__house_of_commons_library_msoa_names_v3') }} as msoa_name
    on areas.oa_type = 'M'
    and areas.oa_code = msoa_name.msoa_code
