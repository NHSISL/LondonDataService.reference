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
        -- ETL01 read the financial year from the 7 characters after the file name's first `_`.
        substr(mapping."File_Name", position('_' in mapping."File_Name") + 1, 7) as year_text,
        payment_level."Ordinary_Elective_Long_Stay_Trimpoint_Days" as elective_trim_point_days,
        payment_level."Non_Elective_Long_Stay_Trimpoint_Days" as non_elective_trim_point_days
    from {{ source('ukhd__pb_r_v2', 'dim_Maternity_Prices_Mapping_HRGs_To_6_Payment_Levels') }} as mapping
    inner join {{ source('ukhd__pb_r_v2', 'dim_Maternity_Prices_Delivery_Phase_6_Level') }} as payment_level
        on mapping."Payment_Level" = payment_level."Level"
        and mapping."File_Name" = payment_level."File_Name"
),

maternity_trim_points as (
    select distinct
        hrg_code,
        '{{ var("lds_reference_hrg_maternity_tariff_type", "PBR") }}' as tariff_type,
        -- As ETL01: `2019-20` (or `2019_20`), `19-20` or `1920`, each as 2019-20.
        -- A year that matches none of them is null (its test warns).
        case
            when substr(year_text, 5, 1) in ('-', '_')
                and try_cast(substr(year_text, 1, 4) as integer) is not null
                and try_cast(substr(year_text, 6, 2) as integer) is not null
                then substr(year_text, 1, 4) || '-' || substr(year_text, 6, 2)
            when substr(year_text, 3, 1) in ('-', '_')
                and try_cast(substr(year_text, 1, 2) as integer) is not null
                and try_cast(substr(year_text, 4, 2) as integer) is not null
                then '20' || substr(year_text, 1, 2) || '-' || substr(year_text, 4, 2)
            when try_cast(substr(year_text, 1, 4) as integer) is not null
                then '20' || substr(year_text, 1, 2) || '-' || substr(year_text, 3, 2)
        end as financial_year,
        elective_trim_point_days,
        non_elective_trim_point_days
    from maternity_levels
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
