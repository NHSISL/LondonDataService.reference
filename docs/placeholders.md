# Placeholders

Values assumed until someone confirms them. Remove a row once it is confirmed.

| Value | Where | Assumption | Who confirms |
|---|---|---|---|
| `1900-01-01` | `dbt_project.yml` `lds_reference_open_start` | The early date for open starts | LDS (owner) |
| `9999-12-31` | `dbt_project.yml` `lds_reference_open_end` | The late date for open ends | LDS (owner) |
| `DESC` -> `description` | `config/ukhd.yml` `column_renames` | Output name for DM+D's `DESC` | LDS (owner) |
| `In_Source_Table`, `In_Source_Data` | `config/ukhd.yml` `scd_columns.in_source` | The only names of UKHD's in-source flag (seen in samples) | refresh of the 104 tables |
| `Import_Date`, `Created_Date` | `config/ukhd.yml` `scd_columns.dropped` | UKHD's only other bookkeeping columns (seen in samples) | refresh of the 104 tables |
| Reserved words | `tools/lds_reference_tools/naming.py` `RESERVED` | Snowflake's reserved keywords plus a few from DuckDB | — |
| `2030-03-31` end dates | `seeds/lookups/lookups__hosted_provider.csv` `relationship_to` | Stand for "still hosted" rather than a planned end | LDS (owner) |
| `lookups` | `dbt_project.yml` seeds `+schema` | Schema the lookups load into (Q3) | LDS (owner) |
| 50 | `models/organisation/*.sql` (`step < 50`, `depth < 50`) | Deepest succession chain, grouping walk and tree path | LDS (owner) |
| `TBC_lds_reference_{test,uat,prod}` | `azure-pipelines.yml`: variable groups and Azure DevOps environments | Names to create in Azure DevOps (Q20) | LDS (owner) |
| `TBC_lds_reference_{test,uat,prod}.p8` | `azure-pipelines.yml`: secure files holding each service user's private key | As above | LDS (owner) |
| `XSMALL`, 60 s auto-suspend | `scripts/snowflake-setup.sh` | Enough for the builds; `--warehouse-size` changes the size | LDS (owner), after the first deployed builds |
| Descriptions | `config/column_descriptions.yml` | Written from UKHD samples, not from a published definition | LDS (owner) |
| 40 | `dbt_project.yml` `lds_reference_snomed_max_depth` | Enough steps for SNOMED's deepest IS-A chain (its test fails if not) | LDS (owner), after the first Snowflake build |
| The latest `Created_Date` | `models/ecds_etos/ecds_etos__code_set.sql` | The file UKHD loaded last is the current specification, as ETL01 chose it | LDS (owner) |
| 8 digits, 7th dropped | `macros/dm_plus_d.sql` (`dm_plus_d_bnf_code`, `bnf_subparagraph_code`) | DM+D's BNF codes are 8 digits whose 7th is a padding zero of the subparagraph, as ETL01 treated them | LDS (owner), after the first Snowflake build |
| `ZZ99 ...` country codes | `models/postcode/postcode__postcode.sql` | ETL01's pseudo postcode for each country is still the right one ([postcode.md](postcode.md#pseudo-postcodes)); a test warns if UKHFD's lists lack one | LDS (owner) |
| `PBR` | `dbt_project.yml` `lds_reference_hrg_maternity_tariff_type` | The tariff type of maternity trim points (ETL01's surrogate key 2, [hrg.md](hrg.md#differences-from-etl01)) | LDS (owner) |
| `UNK` | `models/hrg/hrg__trim_point.sql` | ETL01's tariff type for a 2015-16 row whose `PbR_Type` is neither `Standard` nor `ETO` | LDS (owner) |
| Year forms `2021-22`, `21-22`, `2122`; else the first year after the name's timestamp | `macros/hrg.sql`, `models/hrg/hrg__trim_point.sql` | How the maternity price files name their financial year (from the 29 names of December 2026, [hrg.md](hrg.md#financial-years-of-maternity-files)) | LDS (owner), when new files arrive |
| The last published file of each year | `models/hrg/hrg__trim_point.sql` | The maternity trim points of a year are those of its last file (Q32) | LDS (owner) |
| Latest `Effective_From`, then version | `models/icd10/icd10__diagnosis.sql`, `models/opcs4/opcs4__procedure.sql` | The row ETL01 kept for each code (Q31) | LDS (owner) |
| `Code` has the dot, `Alt_Code` has not | `models/icd10/icd10__diagnosis.sql` | How UKHFD's ICD-10 table spells its two codes (from its column names; no sample seen) | LDS (owner), after the first Snowflake build |
| A Active, C Closed, D Dormant, P Proposed | `seeds/lookups/lookups__organisation_status.csv` | What the letters of legacy rows mean (epraccur's published codes); the codes themselves, and the words of current rows, were seen in UKHFD (Dec 2026) | LDS (owner) |
| Wales, Scotland and Northern Ireland rows | `seeds/lookups/lookups__organisation_relationship_mapping.csv` (last five rows) | Each country's commissioner, authority and region relationships, read from the counts of active relationships (Dec 2026), not from an ODS definition (Q44) | LDS (owner) |
| RE8 to RO272 | `seeds/lookups/lookups__organisation_relationship_mapping.csv` (type N) | A practice's primary care network is the PCN it "is partner to" (from the owner's practice query, Dec 2026) | LDS (owner) |
| RO76, RO227, RO315 | `models/organisation/organisation__practice.sql` (`is_gp_practice`) | The ODS roles that make an organisation a GP practice | LDS (owner) |
