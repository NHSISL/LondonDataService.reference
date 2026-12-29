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
| `schema_layouts.<schema>` | How every table of one UKHFD schema is presented, where they share one shape ([design.md](design.md#data-dictionary-code-lists)). A table with `model: false` ignores it. The settings below |
| `schema_layouts.<schema>.column_renames` | Source column name (any case) to output name, for this schema's tables; wins over `column_renames` |
| `schema_layouts.<schema>.drop_columns` | Source columns (any case) not presented. Can't be renamed too, or be the business key |
| `schema_layouts.<schema>.drop_empty_columns` | Source columns (any case) not presented because UKHFD leaves them empty. Each table's source gets the `columns_are_empty` test on those it has, as a warning, in case UKHFD starts filling them |
| `schema_layouts.<schema>.business_key` | One or two source columns that replace UKHFD's key, each either UKHFD's key or a column UKHFD builds it from (`ComputedColumnDefinitions`); the generator refuses any other |
| `schema_layouts.<schema>.column_order` | Output names of business columns, presented first in this order; columns it doesn't name follow in UKHFD's order, and the added columns (`is_in_source`, the period columns) stay last. The generator refuses a name a table doesn't present; a name listed twice is a config error |
| `schema_layouts.<schema>.is_blank_text_null` | `true`: text that is empty or only spaces is presented as null, in every text column kept but the key. Default false |
| `schema_aliases` | UKHFD schema to the folder and model-name prefix (and, for a physical schema, the source name), where snake_case of the schema isn't wanted |
| `output_schema` | The schema each model's table is built in; `{schema}` is its folder. Default `ukhd__{schema}`; it must contain `{schema}` once, and no other `{...}` field (`{{` and `}}` are literal braces). The table is named without the folder ([design.md](design.md#names-in-snowflake)) |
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

## `config/etl01_dictionary.yml`

The map of ETL01's Dictionary tables ([migration.md](migration.md#etl01s-dictionary-tables)). Not
read by the generator or dbt; `tools/tests/test_etl01_dictionary.py` checks it.

| Setting | Meaning |
|---|---|
| `datasets.<id>.name` | A family of datasets that uses reference data |
| `datasets.<id>.is_active` | `true` or `false` once confirmed; `null` until then (Q33) |
| `datasets.<id>.evidence` | Optional: where the family is seen in the LDS repositories |
| `tables[].table` | ETL01's table, `Schema.Table` |
| `tables[].not_required` | Why the table is not rebuilt. Not with `used_by` |
| `tables[].used_by` | The dataset families that use it; it is required if any is active |
| `tables[].models` | The models that replace it, if built (each must exist) |
| `tables[].note` | Optional: what to check or how to rebuild it |
| `tables[].data_elements` | Optional: the NHS Data Dictionary elements that carry the table's codes (CDS v6-3, MHSDS, MSDS, CSDS) |

## `config/data_dictionary_elements.yml`

The coded NHS Data Dictionary elements of the data sets the service supports (CDS v6-3,
[cds-v6-3.md](cds-v6-3.md); MHSDS, MSDS and CSDS, [data-dictionary-elements.md](data-dictionary-elements.md)), and the UKHFD table that holds each one's codes. Not read by the
generator; a test checks it.

| Setting | Meaning |
|---|---|
| `elements[].element` | The data element, as the NHS Data Dictionary names it |
| `elements[].attribute` | The attribute it is the same as, where its name differs |
| `elements[].data_sets` | The submission schemas that carry it: `CDS v6-3 type <nnn>`, `MHSDS`, `MSDS`, `CSDS`. Left out for an element in no current one |
| `elements[].outputs` | The output schemas with a column it describes: `SUS APC`, `SUS OP`, `MHSDS`, `MSDS`, `CSDS`. An element needs `data_sets`, `outputs` or both |
| `elements[].ukhd_table` | `Data_Dictionary.<Table>` in UKHFD; null if UKHFD has no table of its codes (Q40). Presented once configured in `config/ukhd.yml` |
| `elements[].is_new` | True for an element no ETL01 Dictionary table decodes |
| `elements[].note` | Why `ukhd_table` is null (Q40, Q43); that the element is retired or an older name; or that UKHFD renamed its table |

## dbt variables (`dbt_project.yml`)

| Variable | Default | Meaning |
|---|---|---|
| `ukhfd_database` | Not set: env `LDS_REFERENCE_UKHFD_DATABASE`, else `UKHFD` | The database the share is mounted as. A project that installs this one (as `integration_tests/` does) can set the var; it then wins over the environment |
| `lds_reference_open_start` | `1900-01-01` | `effective_from` of a record's first version; null leaves it empty |
| `lds_reference_open_end` | `9999-12-31` | `effective_to` of the latest version; null leaves it empty |
| `lds_reference_prefix_schemas` | Not set: env `LDS_REFERENCE_PREFIX_SCHEMAS`, else `false` | Prefix `dev` schemas with the target schema (`dbt_<user>_ukhd__ods`), for engineers sharing one database ([environments.md](environments.md#schema-names)) |
| `lds_reference_deployed_targets` | `["test", "uat", "prod"]` | Targets never prefixed, whatever `lds_reference_prefix_schemas` says |
| `lds_reference_snomed_max_depth` | `40` | Steps the SNOMED transitive closure is built to; its test fails if too few, and the build stops with an error on a value below 1 ([snomed.md](snomed.md#the-transitive-closure)) |
| `lds_reference_snomed_closure_etl01_rows` | `true` | Add ETL01's extra closure rows (open question Q21) |
| `lds_reference_hrg_maternity_tariff_type` | `PBR` | Tariff type of the maternity trim points in `hrg__trim_point` ([hrg.md](hrg.md#differences-from-etl01)) |

Models under `models/ukhd/` are tables (open question Q2) in a schema per UKHD schema
(`output_schema`: `ukhd__ods`, ...) in every target, unless you opt in to prefixed schemas
([environments.md](environments.md#schema-names)).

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

dbt doesn't read `.env` itself: load it again after every change to it, and in every new terminal.
Reloading only adds or overwrites, so a line you remove keeps its old value until you open a new
terminal. If a variable is set but empty, dbt takes it as a value; an empty `LDS_REFERENCE_DATABASE`
stops dbt with "LDS_REFERENCE_DATABASE is empty".

If you keep your own `~/.dbt/profiles.yml`, you can copy the `lds_reference` profile into it
instead of using `profiles/`.

## Environment variables

Nothing account-specific is committed. The dbt profile (`profiles/profiles.yml`) and
`lds-reference refresh` read:

| Variable | Used by | Meaning |
|---|---|---|
| `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER` | both | Account and user |
| `SNOWFLAKE_ROLE`, `SNOWFLAKE_WAREHOUSE` | both | Role and warehouse (`scripts/snowflake-setup.sh` makes `<database>_WH_<size>`) |
| `SNOWFLAKE_AUTHENTICATOR` | both | Default `externalbrowser` |
| `SNOWFLAKE_PRIVATE_KEY_PATH` | both | Key-pair authentication: optional for `refresh`, required by dbt's deployed targets (`test`, `uat`, `prod`), which never use `SNOWFLAKE_AUTHENTICATOR` |
| `SNOWFLAKE_PRIVATE_KEY_PASSPHRASE` | both | The key's passphrase, if it has one |
| `LDS_REFERENCE_DATABASE` | dbt | Database the models are built in |
| `LDS_REFERENCE_SCHEMA` | dbt | Target schema: the prefix when `LDS_REFERENCE_PREFIX_SCHEMAS` is on (default `dbt_<user>`, `.`, `@` and `-` made `_`); otherwise only for anything without a `+schema` |
| `LDS_REFERENCE_PREFIX_SCHEMAS` | dbt | `true` prefixes `dev` schemas with the target schema; default off ([environments.md](environments.md#schema-names)) |
| `LDS_REFERENCE_TARGET` | dbt | Profile target: `dev` (default), `test`, `uat` or `prod` ([environments.md](environments.md)) |
| `LDS_REFERENCE_UKHFD_DATABASE` | dbt | The share's database, if not `UKHFD` |

`lds-reference refresh --database NAME` reads a share mounted under another name.
