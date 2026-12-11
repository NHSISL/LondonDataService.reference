{#-
    Every pseudo postcode (ZZ99 ...) in UKHFD's three lists, with the country or location it
    stands for and the list it is from (docs/postcode.md#pseudo-postcodes). A pseudo postcode can
    stand for several countries in the Commissioner Assignment Method lists.
-#}
select
    psuedo_postcode as pseudo_postcode,
    countries_locations as country_or_location,
    'ODS.Postcode_Country_Pseudo_Codes_SCD' as source_table,
    is_in_source,
    effective_from
from {{ ref('ods__postcode_country_pseudo_codes') }}

union all

select
    pseudo_postcode,
    country as country_or_location,
    'Commissioner_Assignment_Method.EU_Pseudo_Postcode_Lookup_SCD' as source_table,
    is_in_source,
    effective_from
from {{ ref('commissioner_assignment_method__eu_pseudo_postcode_lookup') }}

union all

select
    pseudo_postcode,
    country as country_or_location,
    'Commissioner_Assignment_Method.Pseudo_Postcode_Non_EEA_Lookup_SCD' as source_table,
    is_in_source,
    effective_from
from {{ ref('commissioner_assignment_method__pseudo_postcode_non_eea_lookup') }}
