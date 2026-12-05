{#-
  The links of the organisation tree (ETL01 dbo_OrganisationDescendent, #StageOrganisationEdge):
  each places a child organisation under a parent for a period.

  - ODS relationships (organisation__relationship), relationship type the ODS `Rel_Id`, less those
    lookups__organisation_tree_rule excludes. The period is the earliest start and latest end of
    the relationship's legal and operational periods.
  - Successions (`SU1`): an organisation is placed under its final successor, for all time, so
    its history is inherited.
  - Hosting (`HO1`): a hosted provider is placed under its host commissioner, for the hosting
    period (lookups__hosted_provider).

  One row per child, parent and type: the earliest start and latest end of its links.
-#}
with organisation as (
    select organisation_code, primary_role_id from {{ ref('organisation__organisation') }}
),

rule as (
    select * from {{ ref('lookups__organisation_tree_rule') }}
),

-- Each rule as a set to join to (Snowflake can't run these as nested correlated subqueries).
excluded_type as (
    select distinct relationship_id from rule where rule = 'exclude_relationship'
),

-- relationship types kept only between listed roles, and those roles
kept_type as (
    select distinct relationship_id from rule where rule = 'keep_relationship_between_roles'
),

kept_role as (
    select distinct relationship_id, role_id
    from rule
    where rule = 'keep_relationship_between_roles'
),

excluded_parent_role as (
    select distinct relationship_id, role_id
    from rule
    where rule = 'exclude_relationship_to_role'
),

-- organisations with an excluded role (any role, primary or not), left out as children
excluded_organisation as (
    select distinct child_role.organisation_code
    from {{ ref('organisation__role') }} as child_role
    inner join rule
        on rule.rule = 'exclude_organisation_with_role'
        and child_role.role_id = rule.role_id
),

relationship as (
    select
        relationship.organisation_code as organisation_code_child,
        relationship.organisation_code_target as organisation_code_parent,
        relationship.relationship_id as relationship_type,
        -- the earliest and latest of the dates there are; open where there are none
        least(
            coalesce(relationship.start_date, {{ lds_reference.tree_end() }}),
            coalesce(relationship.legal_start_date, {{ lds_reference.tree_end() }}),
            coalesce(relationship.operational_start_date, {{ lds_reference.tree_end() }})
        ) as earliest_start,
        greatest(
            coalesce(relationship.end_date, {{ lds_reference.tree_start() }}),
            coalesce(relationship.legal_end_date, {{ lds_reference.tree_start() }}),
            coalesce(relationship.operational_end_date, {{ lds_reference.tree_start() }})
        ) as latest_end
    from {{ ref('organisation__relationship') }} as relationship
    inner join organisation as child
        on relationship.organisation_code = child.organisation_code
    inner join organisation as parent
        on relationship.organisation_code_target = parent.organisation_code
    left join excluded_type
        on relationship.relationship_id = excluded_type.relationship_id
    left join kept_type
        on relationship.relationship_id = kept_type.relationship_id
    left join kept_role as kept_child
        on relationship.relationship_id = kept_child.relationship_id
        and child.primary_role_id = kept_child.role_id
    left join kept_role as kept_parent
        on relationship.relationship_id = kept_parent.relationship_id
        and parent.primary_role_id = kept_parent.role_id
    left join excluded_parent_role
        on relationship.relationship_id = excluded_parent_role.relationship_id
        and parent.primary_role_id = excluded_parent_role.role_id
    left join excluded_organisation
        on relationship.organisation_code = excluded_organisation.organisation_code
    where excluded_type.relationship_id is null
        -- a kept-between-roles type needs one of its roles at both ends (no role is not one)
        and (
            kept_type.relationship_id is null
            or (kept_child.role_id is not null and kept_parent.role_id is not null)
        )
        and excluded_parent_role.relationship_id is null
        and excluded_organisation.organisation_code is null
),

link as (
    select
        organisation_code_child,
        organisation_code_parent,
        relationship_type,
        case
            when earliest_start = {{ lds_reference.tree_end() }} then {{ lds_reference.tree_start() }}
            else earliest_start
        end as relationship_start_date,
        case
            when latest_end = {{ lds_reference.tree_start() }} then {{ lds_reference.tree_end() }}
            else latest_end
        end as relationship_end_date
    from relationship

    union all

    select
        successor.organisation_code,
        successor.organisation_code_final_successor,
        'SU1',
        {{ lds_reference.tree_start() }},
        {{ lds_reference.tree_end() }}
    from {{ ref('organisation__successor') }} as successor
    where successor.successor_type = 'Successor'
        and successor.organisation_code_final_successor is not null

    union all

    select
        hosted.organisation_code_provider,
        hosted.organisation_code_commissioner,
        'HO1',
        hosted.relationship_from,
        hosted.relationship_to
    from {{ ref('lookups__hosted_provider') }} as hosted
)

select
    link.organisation_code_child,
    child.primary_role_id as primary_role_id_child,
    link.organisation_code_parent,
    parent.primary_role_id as primary_role_id_parent,
    link.relationship_type,
    min(link.relationship_start_date) as relationship_start_date,
    max(link.relationship_end_date) as relationship_end_date
from link
inner join organisation as child
    on link.organisation_code_child = child.organisation_code
inner join organisation as parent
    on link.organisation_code_parent = parent.organisation_code
group by
    link.organisation_code_child,
    child.primary_role_id,
    link.organisation_code_parent,
    parent.primary_role_id,
    link.relationship_type
