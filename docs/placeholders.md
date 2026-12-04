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
| Descriptions | `config/column_descriptions.yml` | Written from UKHD samples, not from a published definition | LDS (owner) |
