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
| `ODS_API.Organisation_SCD` key `OrgId_extension`, `Concept_SCD` key `id` | `config/ukhd.yml` `business_key` (UKHFD lists none) | One latest row per value (ETL01 joined organisations on `OrgId_extension`) | LDS (owner): no duplicates among `Is_Latest = 1` rows |
| 50 | `models/organisation/*.sql` (`step < 50`, `depth < 50`) | Deepest succession chain, grouping walk and tree path | LDS (owner) |
| `TBC_lds_reference_{test,uat,prod}` | `azure-pipelines.yml`: variable groups and Azure DevOps environments | Names to create in Azure DevOps (Q20) | LDS (owner) |
| `TBC_lds_reference_{test,uat,prod}.p8` | `azure-pipelines.yml`: secure files holding each service user's private key | As above | LDS (owner) |
| `XSMALL`, 60 s auto-suspend | `scripts/snowflake-setup.sh` | Enough for the builds; `--warehouse-size` changes the size | LDS (owner), after the first deployed builds |
| Descriptions | `config/column_descriptions.yml` | Written from UKHD samples, not from a published definition | LDS (owner) |
