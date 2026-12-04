# Configuration

## `config/ukhd.yml`

| Setting | Meaning |
|---|---|
| `table_prefix` | Prefix of share objects: UKHFD names a table `Table_Name` in its metadata and `dim_Table_Name` in the share |
| `scd_columns.is_latest`, `.effective_from`, `.effective_to` | UKHD's SCD column names. A table without all three is refused |
| `scd_columns.in_source` | UKHD's "still in the supplier's file" columns; the first a table has becomes `is_in_source` |
| `scd_columns.dropped` | Other UKHD bookkeeping columns, not presented |
| `drop_column_prefixes` | Source columns starting with these (any case) are not presented |
| `column_renames` | Source column name (any case) to output name, where snake_case would be a reserved word or unclear |
| `schema_aliases` | UKHFD schema to the folder and model-name prefix, where snake_case of the schema isn't wanted |
| `tables[].schema`, `.table` | The table as UKHFD's `Release_Details` views name it (no `dim_` prefix) |
| `tables[].source_db` | `Source_DB` in `All_Available_Tables`; default `UKHD` |
| `tables[].history` | Also make a `__history` model; default false |

`config/column_descriptions.yml` maps recurring source columns (any case) to descriptions, which
may use doc blocks from `models/docs/`.

`integration_tests/config/` must match these files apart from `tables` (checked by
`test_integration_config_matches_root_config_apart_from_tables`).

## dbt variables (`dbt_project.yml`)

| Variable | Default | Meaning |
|---|---|---|
| `ukhfd_database` | env `LDS_REFERENCE_UKHFD_DATABASE`, else `UKHFD` | The database the share is mounted as |
| `lds_reference_open_start` | `1900-01-01` | `effective_from` of a record's first version; null leaves it empty |
| `lds_reference_open_end` | `9999-12-31` | `effective_to` of the latest version; null leaves it empty |

Models under `models/ukhd/` are tables in schema `ukhd` (dbt's default naming: `<target schema>_ukhd`);
see open questions Q2 and Q3.

## Environment variables

Nothing account-specific is committed. The dbt profile (`profiles/profiles.yml`) and
`lds-reference refresh` read:

| Variable | Used by | Meaning |
|---|---|---|
| `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER` | both | Account and user |
| `SNOWFLAKE_ROLE`, `SNOWFLAKE_WAREHOUSE` | both | Role and warehouse |
| `SNOWFLAKE_AUTHENTICATOR` | both | Default `externalbrowser` |
| `SNOWFLAKE_PRIVATE_KEY_PATH` | refresh | Key-pair authentication instead |
| `LDS_REFERENCE_DATABASE` | dbt | Database the models are built in |
| `LDS_REFERENCE_SCHEMA` | dbt | Target schema; default `dbt_<user>` |
| `LDS_REFERENCE_TARGET` | dbt | Profile target; default `dev` |
| `LDS_REFERENCE_UKHFD_DATABASE` | dbt | The share's database, if not `UKHFD` |

`lds-reference refresh --database NAME` reads a share mounted under another name.
