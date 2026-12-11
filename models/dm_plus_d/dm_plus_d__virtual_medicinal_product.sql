{#-
    Each virtual medicinal product (VMP) with its BNF and ATC codes, defined daily dose, forms,
    route, controlled drug category and the descriptions of its codes: ETL01's
    Publish.DM+D_VirtualMedicinalProduct, keyed by VPID (docs/dm-plus-d.md).
-#}
with vmp as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__vmp_virtual_medicinal_products'), 'vpid') }}
),

bnf as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__bnf_virtual_medicinal_products_to_bnf_and_atc_map'), 'vpid') }}
),

unit_of_measure as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__lookup_supplier_unit_of_measure'), 'cd') }}
),

prescribing_status as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__lookup_virtual_product_prescribing_status'), 'cd') }}
),

dose_form_indicator as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__lookup_dose_form_indicator'), 'cd') }}
),

vmp_ontology_drug_form as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__vmp_ontology_drug_form'), 'vpid') }}
),

lookup_ontology_form_route as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__lookup_ontology_form_route'), 'cd') }}
),

vmp_drug_form as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__vmp_drug_form'), 'vpid') }}
),

lookup_form as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__lookup_form'), 'cd') }}
),

vmp_drug_route as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__vmp_drug_route'), 'vpid') }}
),

lookup_route as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__lookup_route'), 'cd') }}
),

vmp_control_drug_info as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__vmp_control_drug_info'), 'vpid') }}
),

lookup_control_drug_category as (
    {{ lds_reference.dm_plus_d_latest(ref('dm_plus_d__lookup_control_drug_category'), 'cd') }}
),

ontology_form_route as (
    select vmp_ontology_drug_form.vpid, lookup_ontology_form_route.description
    from vmp_ontology_drug_form
    left join lookup_ontology_form_route
        on vmp_ontology_drug_form.formcd = lookup_ontology_form_route.cd
),

drug_form as (
    select vmp_drug_form.vpid, lookup_form.description
    from vmp_drug_form
    left join lookup_form
        on vmp_drug_form.formcd = lookup_form.cd
),

drug_route as (
    select vmp_drug_route.vpid, lookup_route.description
    from vmp_drug_route
    left join lookup_route
        on vmp_drug_route.routecd = lookup_route.cd
),

control_drug_category as (
    select vmp_control_drug_info.vpid, lookup_control_drug_category.description
    from vmp_control_drug_info
    left join lookup_control_drug_category
        on vmp_control_drug_info.catcd = lookup_control_drug_category.cd
),

coded as (
    select
        vmp.*,
        {{ lds_reference.dm_plus_d_bnf_code('bnf.bnf') }} as bnf_code,
        bnf.atc as atc_code,
        bnf.ddd as defined_daily_dose,
        bnf.ddd_uomcd
    from vmp
    left join bnf
        on vmp.vpid = bnf.vpid
)

select
    coded.vpid,
    coded.vtmid,
    coded.nm as name,
    coded.bnf_code,
    {{ lds_reference.bnf_subparagraph_code('coded.bnf_code') }} as bnf_subparagraph_code,
    coded.atc_code,
    coded.pres_statcd as prescribing_status_code,
    prescribing_status.description as prescribing_status,
    coded.df_indcd as dose_form_indicator_code,
    dose_form_indicator.description as dose_form_indicator,
    coded.udfs as unit_dose_form_size,
    unit_dose_form_unit.description as unit_dose_form_unit,
    unit_dose_unit.description as unit_dose_unit_of_measure,
    coded.defined_daily_dose,
    defined_daily_dose_unit.description as defined_daily_dose_unit,
    ontology_form_route.description as ontology_form_route,
    drug_form.description as drug_form,
    drug_route.description as drug_route,
    control_drug_category.description as control_drug_category,
    coalesce(coded.sug_f = 1, false) as is_sugar_free,
    coalesce(coded.glu_f = 1, false) as is_gluten_free,
    coalesce(coded.pres_f = 1, false) as is_preservative_free,
    coalesce(coded.cfc_f = 1, false) as is_cfc_free,
    coalesce(coded.invalid = 1, false) as is_invalid,
    coded.combprodcd as combination_product_code,
    coalesce(coded.combprodcd = 1, false) as is_combination_product,
    coalesce(coded.combprodcd = 2, false) as is_component_only_product,
    coalesce(coded.non_availcd = 1, false) as is_actual_product_not_available,
    cast(coded.non_availdt as date) as actual_product_not_available_from,
    coded.is_in_source,
    coded.effective_from
from coded
left join prescribing_status
    on coded.pres_statcd = prescribing_status.cd
left join dose_form_indicator
    on coded.df_indcd = dose_form_indicator.cd
left join unit_of_measure as unit_dose_form_unit
    on coded.udfs_uomcd = unit_dose_form_unit.cd
left join unit_of_measure as unit_dose_unit
    on coded.unit_dose_uomcd = unit_dose_unit.cd
left join unit_of_measure as defined_daily_dose_unit
    on coded.ddd_uomcd = defined_daily_dose_unit.cd
left join ontology_form_route
    on coded.vpid = ontology_form_route.vpid
left join drug_form
    on coded.vpid = drug_form.vpid
left join drug_route
    on coded.vpid = drug_route.vpid
left join control_drug_category
    on coded.vpid = control_drug_category.vpid
