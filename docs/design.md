# Design

What the models hold, and the rules behind them. The tests named here enforce each rule.

## UKHD's tables

Each UKHD dimension in the share is a view `UKHFD.<Schema>."dim_<Table_Name>"`, with mixed-case
names (quoted). Besides its business columns it has UKHD's SCD columns:

| Column | Meaning in UKHD |
|---|---|
| `Is_Latest` | 1 on the latest version of each record, 0 on earlier ones |
| `Effective_From` | When UKHD's load saw this version; empty on a record's first version |
| `Effective_To` | One tick before the next version's start (such as `23:59:59.997`); empty on the latest |
| `In_Source_Table` or `In_Source_Data` | 1 while the record is in the supplier's latest file, 0 once it has gone |
| `Import_Date`, `Created_Date` | UKHD's load bookkeeping |

A record that leaves the supplier's file is not deleted: its latest version stays `Is_Latest = 1`
with `In_Source_* = 0`. The business key of each table is in `Release_Details.SCD_Business_Key_Columns`
(one or two columns). Most tables use `Unique_Column`, which UKHD builds from other columns
(`Release_Details.ComputedColumnDefinitions`): for Data Dictionary tables `Attr_Name`, `Main_Code_Text`
and the three sub-codes joined with `_`.

## Names in Snowflake

Each UKHD schema has a schema of its own, `ukhd__<schema>` (config/ukhd.yml `output_schema`), and
a table is named without its schema: UKHFD's `Data_Dictionary.dim_Treatment_Function_Code_SCD` is
the table `ukhd__data_dictionary.treatment_function_code`. The hand-written models and the seeds
do the same in their schemas: `organisation.edge`, `lookups.hosted_provider`.

dbt model names keep the prefix (`data_dictionary__treatment_function_code`, `organisation__edge`,
`lookups__hosted_provider`), as every model name in a project must be unique: `ref()` and dbt's
docs use the model name, consumers' queries the table name. The generator writes each table's
schema and name into its model's YAML (`config.schema`, `config.alias`); for the rest,
[`macros/generate_alias_name.sql`](../macros/generate_alias_name.sql) drops the folder from the
name. The schema names in dev are the same, unless you opt in to prefixed ones
([environments.md](environments.md#schema-names)).

## The two models

Each configured table gets a **current** model; `history: true` adds a **history** model. They are
separate models so that a model's grain never changes: a consumer of the current model can't be
switched to many rows per key by a setting.

| | `ukhd__<schema>.<table>` | `ukhd__<schema>.<table>__history` |
|---|---|---|
| Rows | the latest version of each business key | every version |
| Business columns | snake_case, in the source's order | the same |
| `is_in_source` | from `In_Source_*`, when the table has one | the same, per version |
| `effective_from` | when UKHD started holding the current version | when UKHD started holding this version |
| `effective_to` | — | when UKHD stopped holding it |
| `is_latest` | — (all rows are) | true on each key's latest version |
| Tests | `unique_key` on the business key | `unique_key` on key and `effective_from`; `one_latest_per_key`; `contiguous_periods` |

`Import_Date`, `Created_Date`, UKHD's `Effective_To` and any `_FIVETRAN_*` column are not presented.

### Periods

`effective_from` and `effective_to` form a half-open period: a moment `t` falls in a version when
`effective_from <= t and t < effective_to`. A version's `effective_to` is the next version's
`effective_from`, so a key's versions meet with no gap or overlap (UKHD's own `Effective_To` is not
used). The `contiguous_periods` test checks this.

Open ends are filled with fixed dates, so date-range joins need no null handling: a first version's
`effective_from` is `1900-01-01` (UKHD has no start for it; it means "since before UKHD's
history"), and the latest version's `effective_to` is `9999-12-31`. Both are dbt variables
(`lds_reference_open_start`, `lds_reference_open_end`); set either to null to leave those dates empty.

### Effective dates are not validity dates

`effective_*` say when **UKHD's copy** changed. Many Data Dictionary tables also have `Valid_From`
and `Valid_To`: when the **NHS Data Dictionary** says the code was valid. They are presented as
ordinary columns (`valid_from`, `valid_to`). To ask "what did this code mean on a date", use the
validity dates where the table has them; use the history model's periods to ask "what did UKHD say
on a date". The column descriptions (`models/docs/ukhd_columns.md`) say this on every model.

### Retired codes

The current model keeps records that have gone from the supplier's file, with `is_in_source =
false` and their last values, so that older activity data can still be decoded. Filter on
`is_in_source` to list codes in use.

## Names

- Model: `<schema>__<table>` in snake_case, `_SCD` dropped (`config/ukhd.yml` `schema_aliases` can
  replace the schema part). Columns: snake_case of the source name (`personFamilyName` ->
  `person_family_name`), unless `column_renames` says otherwise.
- Source: `ukhd__<physical schema>` in snake_case, one per UKHFD schema the share objects are in.
  That is the table's `Underlying_Table_Schema`, which can differ from the schema it is configured
  under: most `ODS` tables are in `ODS_Replica`, two in `ODS`. Its sources file sits beside the
  models that read it, or in `models/ukhd/_sources/` when models in several folders do.
- The generator refuses a column whose name would be a reserved word, two columns with the same
  name, or a column named like one the models add, rather than guessing (tests in
  `tools/tests/test_generate.py`).
- Boolean columns the models add are yes/no questions: `is_in_source`, `is_latest`.

## What the generator refuses

`lds-reference generate` stops, listing every problem, when two physical schemas would make one
source name (through `schema_aliases`), or when a configured table:

- is marked discontinued in `All_Available_Tables`, unless its entry has `is_kept_on_discontinue:
  true`. A kept table's description starts with UKHFD's discontinued date and note (from
  `Release_Details.Discontinued_Tables`), and its `config.meta` has `is_discontinued` and `discontinued_on`;
- appears as an `Original_Table_Name` in `Data_Dictionary_Table_Name_Changes` (it has been renamed:
  configure the new table);
- lacks UKHD's SCD columns, a business key, or has a key column it can't find.

A configured table missing from `metadata/ukhd.json` is a warning: it has not been refreshed yet.

## Source-only tables

A table configured with `model: false` gets no generated model: `generate` declares it in its
schema's source (`ukhd__<physical schema>`) with its columns and data types, and
`config.meta.is_source_only`, licence and `is_licence_even_more_care_required`. Hand-written models
read it with `source()`. Only the discontinued and renamed checks apply: it needs no SCD columns
or business key. The `ODS_API` objects, the base of the organisation tree, are configured this
way.

## Lookups (seeds)

`seeds/lookups/` holds lookups LDS maintains, carried over from ETL01, loaded with `dbt seed` into
the `lookups` schema (each named without `lookups__`: `lookups.hosted_provider`) and documented and
tested in `_lookups__seeds.yml`:

- `lookups__hosted_provider`: which providers each commissioner hosts, and when.
- `lookups__organisation_relationship_mapping`: which ODS roles and relationships build the
  organisation tree (authority, parent and region), as ETL01's `dbo_Organisation` used it.
- `lookups__organisation_tree_rule`, `lookups__organisation_role_group` and
  `lookups__dissemination_anchor`: the tree's rules, the provider roles and London's anchor
  organisations ([organisation.md](organisation.md)).

Both are public information. Edit the CSV to change one.

## Generated files

Everything under `models/ukhd/` with the `GENERATED by lds_reference_tools` first line is written by
the generator: never edit it. `lds-reference generate --check` (run by `pytest`, so by CI) fails when
the committed files differ from what the config and snapshot produce. Files without that line are
left alone, so hand-written models can sit beside them.
