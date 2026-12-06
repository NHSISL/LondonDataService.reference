{#-
  The descendents of each anchor organisation (lookups__dissemination_anchor: London's ICBs and
  national grouping), one row per anchor and descendent, as ETL01's
  NELCSU.OrganisationDisseminationDescendent view gave them for dissemination.
-#}
with provider_role as (
    select distinct role_id
    from {{ ref('lookups__organisation_role_group') }}
    where role_group = 'provider'
),

anchor as (
    select distinct organisation_code from {{ ref('lookups__dissemination_anchor') }}
)

select
    descendent.organisation_code_root as organisation_code_anchor,
    descendent.organisation_code_child as organisation_code_descendent,
    descendent.primary_role_id_child as primary_role_id_descendent,
    min(descendent.path_start_date) as relationship_effective_start_date,
    max(descendent.path_end_date) as relationship_effective_end_date,
    provider_role.role_id is not null as is_provider,
    max(case when descendent.path like '%{HO1}%' then 1 else 0 end) = 1 as is_hosted_provider,
    min(descendent.depth) as depth
from {{ ref('organisation__descendent') }} as descendent
inner join anchor
    on descendent.organisation_code_root = anchor.organisation_code
left join provider_role
    on descendent.primary_role_id_child = provider_role.role_id
group by
    descendent.organisation_code_root,
    descendent.organisation_code_child,
    descendent.primary_role_id_child,
    provider_role.role_id
