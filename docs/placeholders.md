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
| `PbR_v2` (`UKHD`) | `config/ukhd.yml`: the HRG trim point sources | The schema and catalogue ETL01's `UKHD_PbR_v2` names; the refresh reports it if not | refresh |
| `CV3_Template_SCD`, `CV3_OPCS4_Cross_Mapping_SCD`, `CV3_ICD10_Cross_Mapping_SCD`, `CV3_Description_Change_SCD` | `config/ukhd.yml`: `Read_Codes` | UKHFD's table names, inferred from `ComputedColumnDefinitions` (Q27) | refresh |
| `CV2_ATC_Map_SCD`, `CV3_ICD9_Cross_Mapping_SCD`, `CV3_OPCS4_Anatomical_Cross_Mapping_SCD`, `KV2_SCD` | `config/ukhd.yml`: `Read_Codes` | UKHFD's table names, from the release exports seen | refresh |
| `ZZ99 ...` country codes | `models/postcode/postcode__postcode.sql` | ETL01's pseudo postcode for each country is still the right one ([postcode.md](postcode.md#pseudo-postcodes)) | LDS (owner); a test against `ODS.Postcode_Country_Pseudo_Codes_SCD` after a refresh |
| `ODS.Postcode_Country_Pseudo_Codes_SCD` | `config/ukhd.yml` | The table's name (not in the exports seen) | refresh |
| `ICD10`, `OPCS4` table names | `config/ukhd.yml` | The names ETL01's sources had in UKHD | refresh |
