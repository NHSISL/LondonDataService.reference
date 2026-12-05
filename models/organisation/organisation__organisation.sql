{#-
  One row per organisation ODS knows, from its latest ODS record (ETL01 dbo.Organisation): name,
  address, primary role, dates and its authority, parent and region (organisation__grouping).
-#}
with organisation as (
    select * from {{ ref('ods_api__organisation') }}
),

primary_role as (
    select organisation_code, role_id, role_name
    from {{ ref('organisation__role') }}
    where is_primary_role
    qualify row_number() over (
        partition by organisation_code order by is_active desc, start_date desc, role_id
    ) = 1
),

organisation_date as (
    select
        "register_id" as register_id,
        max(case when "DateType" = 'Legal' then "DateStart" end) as legal_start_date,
        max(case when "DateType" = 'Legal' then "DateEnd" end) as legal_end_date,
        max(case when "DateType" = 'Operational' then "DateStart" end) as operational_start_date,
        max(case when "DateType" = 'Operational' then "DateEnd" end) as operational_end_date
    from {{ source('ukhd__ods_api', 'dim_Organisation_Date') }}
    group by "register_id"
)

select
    organisation.org_id_extension as organisation_code,
    organisation.name as organisation_name,
    organisation.org_record_class as organisation_record_class,
    organisation.status,
    organisation.status = 'Active' as is_active,
    primary_role.role_id as primary_role_id,
    primary_role.role_name as primary_role_name,
    organisation.addr_ln1 as address_line_1,
    organisation.addr_ln2 as address_line_2,
    organisation.addr_ln3 as address_line_3,
    organisation.town,
    organisation.county,
    organisation.post_code as postcode,
    organisation.country,
    organisation.uprn,
    organisation_date.legal_start_date,
    organisation_date.legal_end_date,
    organisation_date.operational_start_date,
    organisation_date.operational_end_date,
    coalesce(organisation_date.legal_start_date, organisation_date.operational_start_date)
        as start_date,
    coalesce(organisation_date.legal_end_date, organisation_date.operational_end_date) as end_date,
    organisation.last_change_date,
    org_grouping.organisation_code_health_authority,
    org_grouping.organisation_code_parent,
    org_grouping.organisation_code_national_grouping,
    organisation.is_in_source
from organisation
left join primary_role
    on organisation.org_id_extension = primary_role.organisation_code
left join organisation_date
    on organisation.register_id = organisation_date.register_id
left join {{ ref('organisation__grouping') }} as org_grouping
    on organisation.org_id_extension = org_grouping.organisation_code
