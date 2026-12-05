{#-
  The descendents of each anchor organisation (lookups__dissemination_anchor: London's ICBs and
  national grouping), one row per anchor and descendent, as ETL01's
  NELCSU.OrganisationDisseminationDescendent view gave them for dissemination.
-#}
with provider_role as (
    select role_id
    from {{ ref('lookups__organisation_role_group') }}
    where role_group = 'provider'
)

select
    descendent.organisation_code_root as organisation_code_anchor,
    descendent.organisation_code_child as organisation_code_descendent,
    descendent.primary_role_id_child as primary_role_id_descendent,
    min(descendent.path_start_date) as relationship_effective_start_date,
    max(descendent.path_end_date) as relationship_effective_end_date,
    coalesce(
        descendent.primary_role_id_child in (select role_id from provider_role), false
    ) as is_provider,
    max(case when descendent.path like '%{HO1}%' then 1 else 0 end) = 1 as is_hosted_provider,
    min(descendent.depth) as depth
from {{ ref('organisation__descendent') }} as descendent
where descendent.organisation_code_root in (
    select organisation_code from {{ ref('lookups__dissemination_anchor') }}
)
group by
    descendent.organisation_code_root,
    descendent.organisation_code_child,
    descendent.primary_role_id_child
