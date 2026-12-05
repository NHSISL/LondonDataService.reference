{#-
  Each organisation's ODS relationships to other organisations (ETL01
  dbo.OrganisationRelationship), from its latest ODS record. Only relationships to organisations ODS
  knows are kept.
-#}
with organisation as (
    select register_id, org_id_extension as organisation_code
    from {{ ref('ods_api__organisation') }}
),

relationship as (
    select
        "register_id" as register_id,
        "uniqueRelId" as unique_relationship_id,
        "TargetExtension" as organisation_code_target,
        "Rel_Id" as relationship_id,
        "TargetprimaryRoleId" as target_primary_role_id,
        "TargetAssigningAuthorityName" as target_assigned_by,
        "Rel_Status" = 'Active' as is_active
    from {{ source('ukhd__ods_api', 'dim_Rel') }}
),

relationship_date as (
    {{ lds_reference.ods_api_dates(source('ukhd__ods_api', 'dim_Rel_Date'), 'uniqueRelId') }}
)

select
    organisation.organisation_code,
    relationship.organisation_code_target,
    relationship.relationship_id,
    relationship.target_primary_role_id,
    relationship.target_assigned_by,
    relationship.is_active,
    relationship_date.legal_start_date,
    relationship_date.legal_end_date,
    relationship_date.operational_start_date,
    relationship_date.operational_end_date,
    coalesce(relationship_date.legal_start_date, relationship_date.operational_start_date)
        as start_date,
    coalesce(relationship_date.legal_end_date, relationship_date.operational_end_date) as end_date,
    relationship.unique_relationship_id
from organisation
inner join relationship
    on organisation.register_id = relationship.register_id
inner join organisation as target
    on relationship.organisation_code_target = target.organisation_code
left join relationship_date
    on relationship.register_id = relationship_date.register_id
    and relationship.unique_relationship_id = relationship_date.uniquerelid
