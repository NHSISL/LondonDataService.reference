{#-
    Each HRG's long-stay trim point in days, for each tariff type, financial year and kind of stay
    (elective or non-elective): ETL01's Publish.dbo_HRGTrimPoint, keyed by HRG code instead of
    surrogate keys (docs/hrg.md). From the PbR APC and outpatient procedure tariffs, and the
    maternity delivery phase prices.
-#}
with tariffs as (
    select
        "HRG_Code" as hrg_code,
        "PbR_Type" as pbr_type,
        "Road_Test" as road_test,
        "Effective_From" as effective_from,
        extract(year from "Effective_From") as tariff_year,
        "Elective_long_stay_trimpoint_days" as elective_trim_point_days,
        "Non_elective_long_stay_trimpoint_days" as non_elective_trim_point_days
    from {{ source('ukhd__pb_r', 'dim_APC_and_OPROC') }}
),

-- For each effective date and PbR type, only the rows of its lowest road test (as ETL01; a row
-- without a road test matches none, as in ETL01's join).
lowest_road_test as (
    select effective_from, pbr_type, min(road_test) as road_test
    from tariffs
    group by effective_from, pbr_type
),

tariff_trim_points as (
    select distinct
        tariffs.hrg_code,
        -- 2015/16 had two tariffs: DTR (PbR type `Standard`) and ETO; every other year one, PBR.
        case
            when tariffs.tariff_year <> 2015 then 'PBR'
            when tariffs.pbr_type = 'Standard' then 'DTR'
            when tariffs.pbr_type = 'ETO' then 'ETO'
            else 'UNK'
        end as tariff_type,
        cast(tariffs.tariff_year as {{ dbt.type_string() }})
            || '-' || right(cast(tariffs.tariff_year + 1 as {{ dbt.type_string() }}), 2) as financial_year,
        tariffs.elective_trim_point_days,
        tariffs.non_elective_trim_point_days
    from tariffs
    inner join lowest_road_test
        on tariffs.effective_from = lowest_road_test.effective_from
        and tariffs.pbr_type = lowest_road_test.pbr_type
        and tariffs.road_test = lowest_road_test.road_test
),

-- Maternity HRGs: each file maps HRGs to payment levels, and gives each level's trim points.
maternity_levels as (
    select
        mapping."HRG" as hrg_code,
        mapping."File_Name" as file_name,
        payment_level."Ordinary_Elective_Long_Stay_Trimpoint_Days" as elective_trim_point_days,
        payment_level."Non_Elective_Long_Stay_Trimpoint_Days" as non_elective_trim_point_days
    from {{ source('ukhd__pb_r_v2', 'dim_Maternity_Prices_Mapping_HRGs_To_6_Payment_Levels') }} as mapping
    inner join {{ source('ukhd__pb_r_v2', 'dim_Maternity_Prices_Delivery_Phase_6_Level') }} as payment_level
        on mapping."Payment_Level" = payment_level."Level"
        and mapping."File_Name" = payment_level."File_Name"
),

maternity_files as (
    select
        "File_Name" as file_name,
        max("Created_Date") as created_date
    from {{ source('ukhd__pb_r_v2', 'dim_Maternity_Prices_Mapping_HRGs_To_6_Payment_Levels') }}
    group by "File_Name"
),

-- Positions 1 to 1000 in a file name.
digits as (
    select n from (values (0), (1), (2), (3), (4), (5), (6), (7), (8), (9)) as digit (n)
),

positions as (
    select hundreds.n * 100 + tens.n * 10 + units.n + 1 as position
    from digits as hundreds
    cross join digits as tens
    cross join digits as units
),

-- The financial year written in each file's name: the first `2021-22`, else `21-22`, else `2122`
-- (docs/hrg.md#financial-years-of-maternity-files).
year_candidates as (
    select
        maternity_files.file_name,
        positions.position,
        {{ lds_reference.hrg_financial_year_start('maternity_files.file_name', 'positions.position', 'yyyy-yy') }} as long_form_year,
        {{ lds_reference.hrg_financial_year_start('maternity_files.file_name', 'positions.position', 'yy-yy') }} as short_form_year,
        {{ lds_reference.hrg_financial_year_start('maternity_files.file_name', 'positions.position', 'yyyy') }} as joined_form_year
    from maternity_files
    inner join positions
        on positions.position <= length(maternity_files.file_name)
),

named_years as (
    select
        file_name,
        coalesce(long_form_year, short_form_year, joined_form_year) as year_start
    from year_candidates
    where coalesce(long_form_year, short_form_year, joined_form_year) is not null
    qualify row_number() over (
        partition by file_name
        order by
            case
                when long_form_year is not null then 1
                when short_form_year is not null then 2
                else 3
            end,
            position
    ) = 1
),

-- A name without a year: the first financial year (from 1 April) after the date its timestamp
-- (`20181211...`) gives, as files are published before the year they are for.
file_years as (
    select
        maternity_files.file_name,
        maternity_files.created_date,
        -- The timestamp the name starts with, if it is one (some names start `00000000001234`).
        case
            when {{ lds_reference.hrg_is_digits('maternity_files.file_name', 1, 14) }}
                and try_cast(substr(maternity_files.file_name, 1, 4) as integer) between 2000 and 2099
                and try_cast(substr(maternity_files.file_name, 5, 2) as integer) between 1 and 12
                then substr(maternity_files.file_name, 1, 14)
        end as published_at,
        coalesce(
            named_years.year_start,
            case
                when {{ lds_reference.hrg_is_digits('maternity_files.file_name', 1, 14) }}
                    and try_cast(substr(maternity_files.file_name, 1, 4) as integer) between 2000 and 2099
                    and try_cast(substr(maternity_files.file_name, 5, 2) as integer) between 1 and 12
                    then try_cast(substr(maternity_files.file_name, 1, 4) as integer)
                        + case when try_cast(substr(maternity_files.file_name, 5, 2) as integer) >= 4 then 1 else 0 end
            end
        ) as year_start
    from maternity_files
    left join named_years
        on maternity_files.file_name = named_years.file_name
),

-- Several files can be for one financial year (revisions, pay awards): the one published last, by
-- its name's timestamp; a name without one comes last, then by when UKHD loaded it.
latest_files as (
    select
        file_name,
        cast(year_start as {{ dbt.type_string() }})
            || '-' || right(cast(year_start + 1 as {{ dbt.type_string() }}), 2) as financial_year
    from file_years
    qualify row_number() over (
        partition by year_start
        order by published_at desc nulls last, created_date desc nulls last, file_name desc
    ) = 1
),

maternity_trim_points as (
    select distinct
        maternity_levels.hrg_code,
        '{{ var("lds_reference_hrg_maternity_tariff_type", "PBR") }}' as tariff_type,
        latest_files.financial_year,
        maternity_levels.elective_trim_point_days,
        maternity_levels.non_elective_trim_point_days
    from maternity_levels
    inner join latest_files
        on maternity_levels.file_name = latest_files.file_name
),

trim_points as (
    select *, false as is_from_maternity_prices from tariff_trim_points
    union all
    select *, true as is_from_maternity_prices from maternity_trim_points
)

-- One row for each kind of stay with a trim point.
select
    hrg_code,
    tariff_type,
    financial_year,
    true as is_elective_stay,
    elective_trim_point_days as trim_point_days,
    is_from_maternity_prices
from trim_points
where elective_trim_point_days is not null

union all

select
    hrg_code,
    tariff_type,
    financial_year,
    false as is_elective_stay,
    non_elective_trim_point_days as trim_point_days,
    is_from_maternity_prices
from trim_points
where non_elective_trim_point_days is not null
