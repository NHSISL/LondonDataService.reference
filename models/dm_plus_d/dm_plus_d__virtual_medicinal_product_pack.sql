{#-
    Each virtual medicinal product pack (VMPP) with its pack quantity, Drug Tariff payment category
    and price, and its VMP's BNF code: ETL01's Publish.DM+D_VirtualMedicinalProductPack, keyed by
    VPPID (docs/dm-plus-d.md).
-#}
with vmpp as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__vmpp_virtual_medicine_product_packs'), 'vppid') }}
),

bnf as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__bnf_virtual_medicinal_products_to_bnf_and_atc_map'), 'vpid') }}
),

unit_of_measure as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__lookup_supplier_unit_of_measure'), 'cd') }}
),

vmpp_drug_tariff_info as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__vmpp_drug_tariff_info'), 'vppid') }}
),

lookup_date_payment_category as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__lookup_date_payment_category'), 'cd') }}
),

tariff as (
    select
        vmpp_drug_tariff_info.vppid,
        vmpp_drug_tariff_info.price,
        vmpp_drug_tariff_info.dt,
        lookup_date_payment_category.description as payment_category
    from vmpp_drug_tariff_info
    left join lookup_date_payment_category
        on vmpp_drug_tariff_info.pay_catcd = lookup_date_payment_category.cd
),

coded as (
    select
        vmpp.*,
        {{ lds_reference.dm_plus_d_bnf_code('bnf.bnf') }} as bnf_code
    from vmpp
    left join bnf
        on vmpp.vpid = bnf.vpid
)

select
    coded.vppid,
    coded.vpid,
    coded.nm as name,
    coded.bnf_code,
    {{ lds_reference.bnf_subparagraph_code('coded.bnf_code') }} as bnf_subparagraph_code,
    coded.qtyval as pack_quantity,
    unit_of_measure.description as pack_quantity_unit,
    tariff.payment_category,
    tariff.price,
    cast(tariff.dt as date) as price_applies_from,
    coalesce(coded.invalid = 1, false) as is_invalid,
    coded.combpackcd as combination_pack_code,
    coalesce(coded.combpackcd = 1, false) as is_combination_pack,
    coalesce(coded.combpackcd = 2, false) as is_component_only_pack,
    coded.is_in_source,
    coded.effective_from
from coded
left join unit_of_measure
    on coded.qty_uomcd = unit_of_measure.cd
left join tariff
    on coded.vppid = tariff.vppid
