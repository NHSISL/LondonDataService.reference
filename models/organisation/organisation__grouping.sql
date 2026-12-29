{#-
  Each organisation's authority (A), parent (P) and region (R), as ETL01's dbo_Organisation
  worked them out, and its primary care network (N, added for organisation__practice), through
  lookups__organisation_relationship_mapping:

  1. For the organisation's primary role, the mapping lists which relationships (ODS `Rel_Id`, to
     an organisation with a given primary role) lead to each type. Of the relationships the
     organisation has, the one ending last (still open counts as last) is taken for each type.
  2. A link with generation 0 ends there. Above 0, the target's own link of the same type is
     followed, and so on until a link with generation 0: its target is the answer.

  The relationship's end is its legal end, else its operational end. Unlike
  organisation__relationship, the target need not be an organisation ODS knows (as in ETL01).
-#}
with recursive organisation as (
    select register_id, org_id_extension as organisation_code
    from {{ ref('ods_api__organisation') }}
),

primary_role as (
    select organisation_code, role_id
    from {{ ref('organisation__role') }}
    where is_primary_role
),

relationship_date as (
    {{ lds_reference.ods_api_dates(source('ukhd__ods_api', 'dim_Rel_Date'), 'uniqueRelId') }}
),

link as (
    select
        organisation.organisation_code,
        mapping.relationship_type,
        mapping.relationship_generation,
        relationship."TargetExtension" as organisation_code_target
    from organisation
    inner join primary_role
        on organisation.organisation_code = primary_role.organisation_code
    inner join {{ ref('lookups__organisation_relationship_mapping') }} as mapping
        on primary_role.role_id = mapping.source_role_id
    inner join {{ source('ukhd__ods_api', 'dim_Rel') }} as relationship
        on organisation.register_id = relationship."register_id"
        and mapping.target_rel_id = relationship."Rel_Id"
        and mapping.target_role_id = relationship."TargetprimaryRoleId"
    left join relationship_date
        on relationship."register_id" = relationship_date.register_id
        and relationship."uniqueRelId" = relationship_date.uniquerelid
    qualify row_number() over (
        partition by organisation.organisation_code, mapping.relationship_type
        order by
            coalesce(
                relationship_date.legal_end_date,
                relationship_date.operational_end_date,
                cast('9999-12-31' as date)
            ) desc,
            mapping.relationship_generation,
            relationship."TargetExtension"
    ) = 1
),

walk (organisation_code, relationship_type, relationship_generation, organisation_code_target, step) as (
    select
        cast(organisation_code as varchar),
        cast(relationship_type as varchar),
        cast(relationship_generation as integer),
        cast(organisation_code_target as varchar),
        cast(0 as integer)
    from link

    union all

    select
        cast(walk.organisation_code as varchar),
        cast(walk.relationship_type as varchar),
        cast(next_link.relationship_generation as integer),
        cast(next_link.organisation_code_target as varchar),
        cast(walk.step + 1 as integer)
    from walk
    inner join link as next_link
        on walk.organisation_code_target = next_link.organisation_code
        and walk.relationship_type = next_link.relationship_type
    where walk.relationship_generation > 0
        and walk.step < 50
)

select
    organisation_code,
    max(case when relationship_type = 'A' then organisation_code_target end)
        as organisation_code_health_authority,
    max(case when relationship_type = 'P' then organisation_code_target end)
        as organisation_code_parent,
    max(case when relationship_type = 'R' then organisation_code_target end)
        as organisation_code_national_grouping,
    max(case when relationship_type = 'N' then organisation_code_target end)
        as organisation_code_primary_care_network
from walk
where relationship_generation = 0
group by organisation_code
