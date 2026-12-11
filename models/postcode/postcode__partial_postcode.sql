{#-
    Each postcode district (`AB1`) and sector (`AB1 2`) of the postcodes in postcode__postcode:
    ETL01's Publish.dbo_PartialPostcode, keyed by the partial postcode (docs/postcode.md).
    Pseudo postcodes (ZZ99) give their district but not their sector, as ETL01.
-#}
select distinct
    rtrim(left(postcode, 4)) as partial_postcode,
    false as is_sector
from {{ ref('postcode__postcode') }}

union

select distinct
    rtrim(left(postcode, 4)) || ' ' || substr(postcode, 6, 1) as partial_postcode,
    true as is_sector
from {{ ref('postcode__postcode') }}
where postcode not like 'ZZ99%'
