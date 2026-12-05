{#- Each organisation's ODS roles (ETL01 dbo.OrganisationRole), from its latest ODS record. -#}
with organisation as (
    select register_id, org_id_extension as organisation_code
    from {{ ref('ods_api__organisation') }}
),

role as (
    select
        "register_id" as register_id,
        "uniqueRoleId" as unique_role_id,
        "Role_id" as role_id,
        coalesce("primaryRole", false) as is_primary_role,
        "Status" = 'Active' as is_active
    from {{ source('ukhd__ods_api', 'dim_Role') }}
),

role_date as (
    {{ lds_reference.ods_api_dates(source('ukhd__ods_api', 'dim_Role_Date'), 'uniqueRoleId') }}
)

select
    organisation.organisation_code,
    role.role_id,
    concept.display_name as role_name,
    role.is_primary_role,
    role.is_active,
    role_date.legal_start_date,
    role_date.legal_end_date,
    role_date.operational_start_date,
    role_date.operational_end_date,
    coalesce(role_date.legal_start_date, role_date.operational_start_date) as start_date,
    coalesce(role_date.legal_end_date, role_date.operational_end_date) as end_date,
    role.unique_role_id
from organisation
inner join role
    on organisation.register_id = role.register_id
inner join {{ ref('ods_api__concept') }} as concept
    on role.role_id = concept.id
left join role_date
    on role.register_id = role_date.register_id
    and role.unique_role_id = role_date.uniqueroleid
