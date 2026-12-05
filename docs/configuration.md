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
| `schema_aliases` | UKHFD schema to the folder and model-name prefix (and, for a physical schema, the source name), where snake_case of the schema isn't wanted |
| `tables[].schema`, `.table` | The table as UKHFD's `Release_Details` views name it (no `dim_` prefix) |
| `tables[].source_db` | `Source_DB` in `All_Available_Tables`, which picks the table's catalogue row: a dataset label, not a database (every object is read from the share's database, `ukhfd_database`). Default `UKHD`; `ODS_API` for the `ODS_API` tables |
| `tables[].history` | Also make a `__history` model; default false |
| `tables[].business_key` | One or two columns: the table's business key, only where `SCD_Business_Key_Columns` has no row for it. Refresh refuses a value that differs from UKHFD's own key |
| `tables[].model` | `false` declares the table as a dbt source only, with its columns and data types, for hand-written models; no SCD columns or business key needed. Default true. Can't be combined with `history: true` |
| `tables[].is_kept_on_discontinue` | Keep presenting the table after UKHFD marks it discontinued (it is then frozen, and its description says so); default false, which refuses it. A warning if set on a table that isn't discontinued |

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

## Connecting to Snowflake

You don't edit `profiles/profiles.yml`: it, and `lds-reference refresh`, take every
account-specific value from environment variables (listed below).

1. Copy `.env.example` to `.env` (ignored by git) and fill it in.
2. Load it into your shell, in each new terminal:
   - bash or zsh: `set -a; . ./.env; set +a`
   - PowerShell: `Get-Content .env | Where-Object { $_ -match '^[A-Z_]+=' } | ForEach-Object { $n, $v = $_ -split '=', 2; Set-Item "env:$n" $v }`
3. Check dbt can connect: `dbt debug` (with `DBT_PROFILES_DIR=profiles` set by `.env`; otherwise
   add `--profiles-dir profiles`).
4. Read the metadata: `lds-reference refresh`. With `SNOWFLAKE_AUTHENTICATOR=externalbrowser` a
   browser window opens to sign in, once for `refresh` and once per dbt command.

If you keep your own `~/.dbt/profiles.yml`, you can copy the `lds_reference` profile into it
instead of using `profiles/`.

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
