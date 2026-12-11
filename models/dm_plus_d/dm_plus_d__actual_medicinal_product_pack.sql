{#-
    Each actual medicinal product pack (AMPP) with its AMP's VMP and the AMP's BNF code: ETL01's
    Publish.DM+D_ActualMedicinalProductPack, keyed by APPID (docs/dm-plus-d.md).
-#}
with ampp as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__ampp_actual_medicine_product_packs'), 'appid') }}
),

amp as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__amp_actual_medicinal_products'), 'apid') }}
),

bnf as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__bnf_actual_medicine_products_to_bnf_map'), 'apid') }}
),

coded as (
    select
        ampp.*,
        amp.vpid,
        {{ lds_reference.dm_plus_d_bnf_code('bnf.bnf') }} as bnf_code
    from ampp
    left join amp
        on ampp.apid = amp.apid
    left join bnf
        on ampp.apid = bnf.apid
)

select
    appid,
    apid,
    vppid,
    vpid,
    nm as name,
    bnf_code,
    {{ lds_reference.bnf_subparagraph_code('bnf_code') }} as bnf_subparagraph_code,
    subp as sub_pack,
    coalesce(invalid = 1, false) as is_invalid,
    combpackcd as combination_pack_code,
    coalesce(combpackcd = 1, false) as is_combination_pack,
    coalesce(combpackcd = 2, false) as is_component_only_pack,
    is_in_source,
    effective_from
from coded
