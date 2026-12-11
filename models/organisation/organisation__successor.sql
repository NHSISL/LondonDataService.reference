{#-
  ODS successions (ETL01 dbo.OrganisationSuccessor), from each organisation's latest ODS record,
  with the final successor: the end of the chain of `Successor` links that each take effect after
  the one before (A succeeded by B in 2018, B by C in 2020: A's final successor is C).
-#}
with recursive organisation as (
    select register_id, org_id_extension as organisation_code
    from {{ ref('ods_api__organisation') }}
),

successor as (
    select
        organisation.organisation_code,
        succession."TargetExtension" as organisation_code_successor,
        -- ODS spells the type in either case (`predecessor` as well as `Predecessor`); ETL01's SQL
        -- Server compared without case, Snowflake and DuckDB compare exactly.
        case lower(succession."Type")
            when 'successor' then 'Successor'
            when 'predecessor' then 'Predecessor'
            else succession."Type"
        end as successor_type,
        succession."TargetprimaryRoleId" as successor_primary_role_id,
        succession."TargetAssigningAuthorityName" as successor_assigned_by,
        succession."DateStart" as succession_effective_date,
        succession."uniqueSuccId" as unique_successor_id
    from organisation
    inner join {{ source('ukhd__ods_api', 'dim_Succ') }} as succession
        on organisation.register_id = succession."register_id"
    inner join organisation as target
        on succession."TargetExtension" = target.organisation_code
),

chain (
    organisation_code,
    organisation_code_successor,
    succession_effective_date,
    organisation_code_final_successor,
    final_succession_date,
    step
) as (
    select
        cast(organisation_code as varchar),
        cast(organisation_code_successor as varchar),
        cast(succession_effective_date as date),
        cast(organisation_code_successor as varchar),
        cast(succession_effective_date as date),
        cast(0 as integer)
    from successor

    union all

    select
        cast(chain.organisation_code as varchar),
        cast(chain.organisation_code_successor as varchar),
        cast(chain.succession_effective_date as date),
        cast(next_successor.organisation_code_successor as varchar),
        cast(next_successor.succession_effective_date as date),
        cast(chain.step + 1 as integer)
    from chain
    inner join successor as next_successor
        on chain.organisation_code_final_successor = next_successor.organisation_code
        and next_successor.successor_type = 'Successor'
        and next_successor.succession_effective_date > chain.final_succession_date
    where chain.step < 50
),

final_successor as (
    select
        organisation_code,
        organisation_code_successor,
        succession_effective_date,
        organisation_code_final_successor
    from chain
    qualify row_number() over (
        partition by organisation_code, organisation_code_successor, succession_effective_date
        order by step desc, organisation_code_final_successor
    ) = 1
)

select
    successor.organisation_code,
    successor.organisation_code_successor,
    successor.successor_type,
    successor.successor_primary_role_id,
    successor.successor_assigned_by,
    successor.succession_effective_date,
    final_successor.organisation_code_final_successor,
    successor.unique_successor_id
from successor
left join final_successor
    on successor.organisation_code = final_successor.organisation_code
    and successor.organisation_code_successor = final_successor.organisation_code_successor
    and successor.succession_effective_date = final_successor.succession_effective_date
