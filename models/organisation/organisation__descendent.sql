{#-
  Every organisation under each organisation in the tree (ETL01 dbo.OrganisationDescendent), by
  every path through organisation__edge, with the period the whole path holds.

  - Every organisation that is a parent in some link is a root, and its own descendent at depth 0
    (relationship type `SELF`).
  - Walking down: the children of each descendent are added at the next depth, unless
    lookups__organisation_tree_rule stops the descent (`stop_descent_from_role`: no children
    through that relationship below an organisation with that role).
  - An organisation whose primary role is an `alternate_code_role` also gets an `ALT` child with
    its code + "00" (for data that uses that form of the code), unless an organisation with that
    code exists. Nothing is walked below an `ALT` node.
  - The path's period narrows as it goes: a link starting inside the path's period moves its
    start, a link ending inside it moves its end (as ETL01, a link outside the period leaves it as
    it was).

  `path` spells the path from the root: `[root]-<-{type}-<-[child]-<-...`. A path that would
  return to an organisation already on it is not followed.
-#}
with recursive organisation as (
    select organisation_code, primary_role_id from {{ ref('organisation__organisation') }}
),

edge as (
    select * from {{ ref('organisation__edge') }}
),

rule as (
    select * from {{ ref('lookups__organisation_tree_rule') }}
),

alternate as (
    select
        organisation.organisation_code,
        organisation.organisation_code || '00' as organisation_code_alternate
    from organisation
    inner join rule
        on rule.rule = 'alternate_code_role'
        and organisation.primary_role_id = rule.role_id
    -- not where an organisation already has that code
    left join organisation as existing
        on organisation.organisation_code || '00' = existing.organisation_code
    where existing.organisation_code is null
),

stop as (
    select relationship_id, role_id from rule where rule = 'stop_descent_from_role'
),

-- the steps down from each organisation: its children, and its ALT node
step as (
    select
        organisation_code_parent,
        organisation_code_child,
        primary_role_id_child,
        relationship_type,
        relationship_start_date,
        relationship_end_date
    from edge

    union all

    select
        alternate.organisation_code,
        alternate.organisation_code_alternate,
        organisation.primary_role_id,
        'ALT',
        null,
        null
    from alternate
    inner join organisation
        on alternate.organisation_code = organisation.organisation_code
),

tree (
    organisation_code_root,
    primary_role_id_root,
    organisation_code_parent,
    primary_role_id_parent,
    organisation_code_child,
    primary_role_id_child,
    relationship_type,
    relationship_start_date,
    relationship_end_date,
    path,
    depth,
    path_start_date,
    path_end_date
) as (
    select distinct
        cast(organisation_code_parent as varchar),
        cast(primary_role_id_parent as varchar),
        cast(organisation_code_parent as varchar),
        cast(primary_role_id_parent as varchar),
        cast(organisation_code_parent as varchar),
        cast(primary_role_id_parent as varchar),
        cast('SELF' as varchar),
        {{ lds_reference.tree_start() }},
        {{ lds_reference.tree_end() }},
        cast('[' || organisation_code_parent || ']' as varchar),
        cast(0 as integer),
        {{ lds_reference.tree_start() }},
        {{ lds_reference.tree_end() }}
    from edge

    union all

    select
        cast(tree.organisation_code_root as varchar),
        cast(tree.primary_role_id_root as varchar),
        cast(tree.organisation_code_child as varchar),
        cast(tree.primary_role_id_child as varchar),
        cast(step.organisation_code_child as varchar),
        cast(step.primary_role_id_child as varchar),
        cast(step.relationship_type as varchar),
        -- an ALT node takes the period of the link to the organisation it stands for
        cast(case when step.relationship_type = 'ALT' then tree.relationship_start_date
            else step.relationship_start_date end as date),
        cast(case when step.relationship_type = 'ALT' then tree.relationship_end_date
            else step.relationship_end_date end as date),
        cast(
            tree.path || '-<-{' || step.relationship_type || '}-<-['
            || step.organisation_code_child || ']'
            as varchar
        ),
        cast(tree.depth + 1 as integer),
        cast(case
            when step.relationship_type <> 'ALT'
                and tree.path_start_date < step.relationship_start_date
                and tree.path_end_date > step.relationship_start_date
                then step.relationship_start_date
            else tree.path_start_date
        end as date),
        cast(case
            when step.relationship_type <> 'ALT'
                and tree.path_end_date > step.relationship_end_date
                and tree.path_start_date < step.relationship_end_date
                then step.relationship_end_date
            else tree.path_end_date
        end as date)
    from tree
    inner join step
        on tree.organisation_code_child = step.organisation_code_parent
    left join stop
        on stop.role_id = tree.primary_role_id_child
        and stop.relationship_id = step.relationship_type
    where tree.relationship_type <> 'ALT'
        and stop.role_id is null
        and position('[' || step.organisation_code_child || ']' in tree.path) = 0
        and tree.depth < 50
)

select distinct * from tree
