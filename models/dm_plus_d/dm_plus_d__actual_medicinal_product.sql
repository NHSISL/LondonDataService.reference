{#-
    Each actual medicinal product (AMP) with its supplier, flavour, availability restriction and
    BNF code: ETL01's Publish.DM+D_ActualMedicinalProduct, keyed by APID (docs/dm-plus-d.md).
    As ETL01, the BNF code is its VMP's (the VMP to BNF and ATC map), not the AMP to BNF map's.
-#}
with amp as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__amp_actual_medicinal_products'), 'apid') }}
),

bnf as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__bnf_virtual_medicinal_products_to_bnf_and_atc_map'), 'vpid') }}
),

supplier as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__lookup_supplier'), 'cd') }}
),

flavour as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__lookup_flavour'), 'cd') }}
),

availability_restriction as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__lookup_availability_restriction'), 'cd') }}
),

coded as (
    select
        amp.*,
        {{ lds_reference.dm_plus_d_bnf_code('bnf.bnf') }} as bnf_code
    from amp
    left join bnf
        on amp.vpid = bnf.vpid
)

select
    coded.apid,
    coded.vpid,
    coded.nm as name,
    coded.bnf_code,
    {{ lds_reference.bnf_subparagraph_code('coded.bnf_code') }} as bnf_subparagraph_code,
    coded.suppcd as supplier_code,
    supplier.description as supplier,
    coded.flavourcd as flavour_code,
    flavour.description as flavour,
    coded.avail_restrictcd as availability_restriction_code,
    availability_restriction.description as availability_restriction,
    coalesce(coded.invalid = 1, false) as is_invalid,
    coded.combprodcd as combination_product_code,
    coalesce(coded.combprodcd = 1, false) as is_combination_product,
    coalesce(coded.combprodcd = 2, false) as is_component_only_product,
    coded.is_in_source,
    coded.effective_from
from coded
left join supplier
    on coded.suppcd = supplier.cd
left join flavour
    on coded.flavourcd = flavour.cd
left join availability_restriction
    on coded.avail_restrictcd = availability_restriction.cd
