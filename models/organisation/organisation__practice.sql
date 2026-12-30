{#-
  One row per practice: each organisation whose ODS primary role is in lookups__practice_role
  (prescribing cost centres, GP practices among them, and Scottish and Northern Irish GP
  practices), with its status, roles, address and geography, and its primary care network,
  commissioner, authority and region. Replaces ETL01's dbo.OrganisationMatrixPractice and
  dbo.PracticeMatrix, by ODS code. See docs/organisation.md (Practices).

  - Network, commissioner, authority and region come from organisation__grouping, which follows
    the relationships lookups__organisation_relationship_mapping lists for the practice's role
    (N, P, A and R), the latest of each.
  - The commissioner is followed to its final successor (organisation__successor), so a practice
    whose commissioner has closed still has a current one; authority and region are the current
    commissioner's, else the practice's own.
  - practice_status is from ODS's practice files (UKHFD ODS.All_GP_and_GDP_Practices_SCD), which
    say whether a practice is dormant; status is the ODS API's Active or Inactive.
-#}
with organisation as (
    select * from {{ ref('organisation__organisation') }}
),

practice as (
    select organisation.*
    from organisation
    inner join {{ ref('lookups__practice_role') }} as practice_role
        on organisation.primary_role_id = practice_role.role_id
),

org_grouping as (
    select organisation_code, organisation_code_primary_care_network
    from {{ ref('organisation__grouping') }}
),

secondary_role as (
    select
        organisation_code,
        {{ dbt.listagg("role_id || ': ' || role_name", "', '", "order by role_id") }}
            as secondary_roles
    from {{ ref('organisation__role') }}
    where not is_primary_role
    group by organisation_code
),

-- GP practices: ODS role RO76 (GP practice) in England and Wales, or a Scottish (RO227) or
-- Northern Irish (RO315) GP practice.
gp_practice as (
    select distinct organisation_code
    from {{ ref('organisation__role') }}
    where role_id in ('RO76', 'RO227', 'RO315')
),

-- The latest succession of each organisation that was succeeded.
successor as (
    select organisation_code, organisation_code_final_successor
    from {{ ref('organisation__successor') }}
    where successor_type = 'Successor'
    qualify row_number() over (
        partition by organisation_code
        order by succession_effective_date desc nulls last, organisation_code_final_successor
    ) = 1
),

practice_file as (
    select
        practice_file.organisation_code,
        practice_file.status_code,
        organisation_status.status,
        practice_file.prescribing_setting
    from {{ ref('ods__all_gp_and_gdp_practices') }} as practice_file
    left join {{ ref('lookups__organisation_status') }} as organisation_status
        on practice_file.status_code = organisation_status.status_code
),

postcode as (
    select
        replace(postcode, ' ', '') as postcode_no_space,
        latitude,
        longitude,
        yr2021_oa,
        yr2021_lsoa,
        yr2021_msoa
    from {{ ref('postcode__postcode') }}
),

output_area_2021 as (
    select oa_type, oa_code, coalesce(msoa_hcl_name, oa_name) as oa_name
    from {{ ref('geography__output_area') }}
    where census_year = 2021
)

select
    practice.organisation_code,
    practice.organisation_name,
    practice.status,
    practice.is_active,
    practice_file.status_code as practice_status_code,
    practice_file.status as practice_status,
    coalesce(practice_file.status = 'Dormant', false) as is_dormant,
    practice.primary_role_id,
    practice.primary_role_name,
    secondary_role.secondary_roles,
    gp_practice.organisation_code is not null as is_gp_practice,
    practice_file.prescribing_setting,
    practice.start_date,
    practice.end_date,
    practice.address_line_1,
    practice.address_line_2,
    practice.address_line_3,
    practice.town,
    practice.county,
    practice.postcode,
    practice.country,
    postcode.latitude,
    postcode.longitude,
    postcode.yr2021_oa,
    postcode.yr2021_lsoa,
    lsoa.oa_name as yr2021_lsoa_name,
    postcode.yr2021_msoa,
    msoa.oa_name as yr2021_msoa_name,
    org_grouping.organisation_code_primary_care_network,
    network.organisation_name as organisation_name_primary_care_network,
    practice.organisation_code_parent as organisation_code_commissioner,
    commissioner.organisation_name as organisation_name_commissioner,
    coalesce(successor.organisation_code_final_successor, practice.organisation_code_parent)
        as organisation_code_commissioner_current,
    current_commissioner.organisation_name as organisation_name_commissioner_current,
    coalesce(
        current_commissioner.organisation_code_health_authority,
        practice.organisation_code_health_authority
    ) as organisation_code_authority,
    authority.organisation_name as organisation_name_authority,
    coalesce(
        current_commissioner.organisation_code_national_grouping,
        practice.organisation_code_national_grouping
    ) as organisation_code_region,
    region.organisation_name as organisation_name_region
from practice
left join org_grouping
    on practice.organisation_code = org_grouping.organisation_code
left join organisation as network
    on org_grouping.organisation_code_primary_care_network = network.organisation_code
left join organisation as commissioner
    on practice.organisation_code_parent = commissioner.organisation_code
left join successor
    on practice.organisation_code_parent = successor.organisation_code
left join organisation as current_commissioner
    on coalesce(successor.organisation_code_final_successor, practice.organisation_code_parent)
        = current_commissioner.organisation_code
left join organisation as authority
    on coalesce(
        current_commissioner.organisation_code_health_authority,
        practice.organisation_code_health_authority
    ) = authority.organisation_code
left join organisation as region
    on coalesce(
        current_commissioner.organisation_code_national_grouping,
        practice.organisation_code_national_grouping
    ) = region.organisation_code
left join secondary_role
    on practice.organisation_code = secondary_role.organisation_code
left join gp_practice
    on practice.organisation_code = gp_practice.organisation_code
left join practice_file
    on practice.organisation_code = practice_file.organisation_code
left join postcode
    on replace(practice.postcode, ' ', '') = postcode.postcode_no_space
left join output_area_2021 as lsoa
    on postcode.yr2021_lsoa = lsoa.oa_code
    and lsoa.oa_type = 'L'
left join output_area_2021 as msoa
    on postcode.yr2021_msoa = msoa.oa_code
    and msoa.oa_type = 'M'
