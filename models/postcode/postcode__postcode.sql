{#-
    Each postcode in the ONS/ODS postcode file (gridall, UKHD ODS.Postcode_Grid_Refs_..._SCD)
    with its geography and the pseudo postcode (ZZ99 ...) of its country: ETL01's
    Publish.dbo_Postcode, keyed by the 8-character postcode (docs/postcode.md).
-#}
-- UKHD keys the file by postcode and Char_8_ASCII_Index: one row per postcode, a row still in
-- the source first, then the latest.
with postcodes as (
    select *
    from {{ ref('ods__postcode_grid_refs_eng_wal_sco_and_ni') }}
    qualify row_number() over (
        partition by postcode_8_chars
        order by is_in_source desc, effective_from desc, char_8_ascii_index
    ) = 1
),

-- The country's pseudo postcode, by ETL01's rule (ETL._Custom_Postcode).
by_rule as (
    select
        postcode_8_chars as postcode,
        case
            when postcode_8_chars like 'GY%' then 'ZZ99 3EZ'  -- Guernsey
            when postcode_8_chars like 'JE%' then 'ZZ99 3FZ'  -- Jersey
            when gor_code = 'L99999999' then 'ZZ99 3HZ'  -- Channel Islands
            when gor_code = 'M99999999' or postcode_8_chars like 'IM%' then 'ZZ99 3BZ'  -- Isle of Man
            when gor_code = 'N99999999' or postcode_8_chars like 'BT%' then 'ZZ99 2WZ'  -- Northern Ireland
            when gor_code = 'S99999999' then 'ZZ99 1WZ'  -- Scotland
            when gor_code = 'W99999999' then 'ZZ99 3GZ'  -- Wales
            when gor_code like 'E%' then 'ZZ99 3CZ'  -- England
            when postcode_8_chars like 'ZZ99%' then postcode_8_chars  -- a pseudo postcode itself
        end as pseudo_postcode
    from postcodes
),

-- A postcode the rule doesn't place: the one pseudo postcode of the others in its district
-- (the first 4 characters), as ETL01.
by_district as (
    select rtrim(left(postcode, 4)) as district, max(pseudo_postcode) as pseudo_postcode
    from by_rule
    where pseudo_postcode is not null
    group by rtrim(left(postcode, 4))
    having count(distinct pseudo_postcode) = 1
),

placed_by_district as (
    select
        by_rule.postcode,
        coalesce(by_rule.pseudo_postcode, by_district.pseudo_postcode) as pseudo_postcode
    from by_rule
    left join by_district
        on by_rule.pseudo_postcode is null
        and rtrim(left(by_rule.postcode, 4)) = by_district.district
),

-- Else the one pseudo postcode of the others in its first 2 characters, else England's.
by_area as (
    select left(postcode, 2) as area, max(pseudo_postcode) as pseudo_postcode
    from placed_by_district
    where pseudo_postcode is not null
    group by left(postcode, 2)
    having count(distinct pseudo_postcode) = 1
),

placed as (
    select
        placed_by_district.postcode,
        coalesce(placed_by_district.pseudo_postcode, by_area.pseudo_postcode, 'ZZ99 3CZ') as pseudo_postcode
    from placed_by_district
    left join by_area
        on placed_by_district.pseudo_postcode is null
        and left(placed_by_district.postcode, 2) = by_area.area
)

select
    postcodes.postcode_8_chars as postcode,
    postcodes.postcode_single_space_e_gif as postcode_single_space,
    placed.pseudo_postcode,
    postcodes.date_of_introduction,
    postcodes.date_of_termination,
    postcodes.grid_ref_easting,
    postcodes.grid_ref_northing,
    postcodes.latitude_1m as latitude,
    postcodes.longitude_1m as longitude,
    postcodes.country,
    postcodes.gor_code,
    postcodes.local_authority_district_unitary_authority,
    postcodes.electoral_ward_or_division,
    postcodes.strategic_health_authority,
    postcodes.area_team as area_team_code,
    postcodes.primary_care_organisation,
    postcodes.yr1998_ward_code,
    postcodes.old_pct,
    postcodes.lsoa as yr2001_lsoa,
    postcodes.msoa as yr2001_msoa,
    postcodes.yr2011_oa,
    postcodes.yr2011_lsoa,
    postcodes.yr2011_msoa,
    postcodes.yr2021_oa,
    postcodes.yr2021_lsoa,
    postcodes.yr2021_msoa,
    postcodes.postcode_usertype,
    postcodes.is_in_source,
    postcodes.effective_from
from postcodes
inner join placed
    on postcodes.postcode_8_chars = placed.postcode
