# DM+D products

The hand-written models in `models/dm_plus_d/` rebuild ETL01's four DM+D product tables (from its
`Publish.DM+D_*` procedures) in schema `dm_plus_d` ([names](design.md#names-in-snowflake)), over
the generated current-version models of UKHD's `DMPlusD` tables:

| Model | Table | ETL01 | One row per |
|---|---|---|---|
| `dm_plus_d__virtual_medicinal_product` | `dm_plus_d.virtual_medicinal_product` | `DM+D.VirtualMedicinalProduct` | VMP (`vpid`) |
| `dm_plus_d__virtual_medicinal_product_pack` | `dm_plus_d.virtual_medicinal_product_pack` | `DM+D.VirtualMedicinalProductPack` | VMPP (`vppid`) |
| `dm_plus_d__actual_medicinal_product` | `dm_plus_d.actual_medicinal_product` | `DM+D.ActualMedicinalProduct` | AMP (`apid`) |
| `dm_plus_d__actual_medicinal_product_pack` | `dm_plus_d.actual_medicinal_product_pack` | `DM+D.ActualMedicinalProductPack` | AMPP (`appid`) |

Each product gets the descriptions of its codes (prescribing status, dose form indicator, units of
measure, forms, route, controlled drug category, supplier, flavour, availability restriction,
payment category) and its BNF code. ETL01's other DM+D tables (availability restrictions, dose
forms, prescribing statuses, virtual therapeutic moieties, combination pack contents) are the
generated models of the same tables (`ukhd__dm_plus_d.*`).

## Which row

ETL01 took each product's latest version, and for each code or child row the latest version with
`outer apply (select top (1) ... order by Effective_From desc)`. Here every table is its current
version (one row per UKHD key), and macro `dm_plus_d_latest` (`macros/dm_plus_d.sql`) picks one row
per product or code: a row still in the source first, then the latest, then the lowest
`unique_column`, so the choice doesn't vary between builds. A VMP with several forms or routes
gets one of them, as in ETL01.

As ETL01, products no longer in UKHFD's latest load are kept; `is_in_source` says which they are.

## BNF codes

The share holds DM+D's BNF codes as numbers, so a leading zero is lost (`4070101`). `bnf_code` is
the code padded back to 8 digits (`04070101`): chapter, section, paragraph and subparagraph, 2
digits each. `bnf_subparagraph_code` drops the 7th digit (`0407011`): the 7-character
subparagraph code of `bnf__chapter` ([bnf.md](bnf.md)). It replaces ETL01's `SK_BNFChapterID`.

| Model | BNF code from |
|---|---|
| VMP | Its row in the VMP to BNF and ATC map |
| VMPP | Its VMP's row in the VMP to BNF and ATC map |
| AMP | Its VMP's row in the VMP to BNF and ATC map, as ETL01 (open question Q23) |
| AMPP | Its AMP's row in the AMP to BNF map |

## Differences from ETL01

- Keyed by DM+D identifiers; surrogate keys are not carried over. Where ETL01 kept a code in an
  `SK_` column (prescribing status, dose form, availability restriction), there is the code and
  its description.
- ETL01 matched the VMP to BNF map to the period of the product's version; here both are their
  current versions.
- ETL01 joined the AMPP's and VMPP's unpadded 8-digit BNF codes to 7-character chapter codes, so
  their `SK_BNFChapterID` never matched; every product here has `bnf_subparagraph_code`.
- ETL01's `IsCombinationProduct` (and `IsCombinedPack`) was true for either code; here
  `combination_product_code` is kept and `is_combination_product` and `is_component_only_product`
  are each code.
- Which of several rows is used is deterministic (above), where ETL01's could vary.
