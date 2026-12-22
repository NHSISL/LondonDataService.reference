# lds.reference

Reference data for the London Data Service (LDS): simple, documented dbt models over the UK Health
Dimensions (UKHD) tables in the UKHFD Snowflake share, for anyone who uses that share.

UKHD presents each code list or lookup as a slowly changing dimension (SCD2): every version of every
record, with UKHD's load dates. This project turns each table you ask for into:

- **`ukhd__<schema>.<table>`**: the current version of each record, one row per business key,
  with snake_case column names. Records that have gone from the supplier's file are kept, flagged
  `is_in_source = false`, so older data can still be decoded.
- **`ukhd__<schema>.<table>__history`** (when asked for): every version, with `effective_from`,
  `effective_to` and `is_latest`, as half-open periods that meet with no gaps.

For example, UKHFD's `Data_Dictionary.dim_Treatment_Function_Code_SCD` becomes the table
`ukhd__data_dictionary.treatment_function_code` (the dbt model
`data_dictionary__treatment_function_code`: [names](docs/design.md#names-in-snowflake)). Every model has its own YAML file describing each column,
including how UKHD's `effective_*` dates differ from the Data Dictionary's `valid_*` dates
([docs/design.md](docs/design.md)).

This project replaces the "Dictionary" service that ran on SQL Server (ETL01)
([docs/migration.md](docs/migration.md)). It may later hold reference data from other sources.

> **Not affiliated with Facts and Dimensions Ltd.** UKHD, UK Health Facts and the UKHFD share are
> theirs. This repository holds only code and metadata, never their data. Each table has its own
> licence (recorded in each model's `config.meta.licence`): check it before you use or share the outputs.

## How it works

```
config/ukhd.yml ──┐                          ┌─> models/ukhd/<schema>/<model>.sql  (generated)
                  ├─> lds-reference generate ┤
metadata/ukhd.json┘   (offline, checked      └─> models/ukhd/<schema>/<model>.yml  (generated)
       ^               in CI)
       └── lds-reference refresh (reads UKHFD's Release_Details views; needs the share)
```

1. [`config/ukhd.yml`](config/ukhd.yml) lists the tables to present. Only listed tables get models.
2. `lds-reference refresh` reads UKHFD's `Release_Details` views and `INFORMATION_SCHEMA.COLUMNS`
   for those tables (key, columns, description, licence) into [`metadata/ukhd.json`](metadata/ukhd.json).
3. `lds-reference generate` writes the models and their YAML from the two. Two macros
   ([`macros/ukhd.sql`](macros/ukhd.sql)) hold all the SQL.

## Quick start

```bash
python -m venv .venv && . .venv/bin/activate
pip install -r requirements-dev.txt && pip install -e ".[snowflake]"
pytest                                    # generator tests, and generated files are current
(cd integration_tests && dbt deps && dbt seed --profiles-dir . && dbt build --profiles-dir .)
```

With access to the share (copy `.env.example` to `.env` and load it first: see
[Connecting to Snowflake](docs/configuration.md#connecting-to-snowflake)):

```bash
lds-reference refresh      # reads Release_Details; rewrites metadata/ukhd.json
lds-reference generate     # rewrites models/ukhd/
dbt build --profiles-dir profiles
```

To add a table, see [docs/adding-a-table.md](docs/adding-a-table.md). To contribute, see
[CONTRIBUTING.md](CONTRIBUTING.md).

## Documentation

| Page | What it covers |
|---|---|
| [docs/dbt-docs.md](docs/dbt-docs.md) | The dbt docs site on GitHub Pages: <https://nhsisl.github.io/LondonDataService.reference/> |
| [docs/design.md](docs/design.md) | What the models hold and why: keys, periods, retired codes |
| [docs/configuration.md](docs/configuration.md) | `config/ukhd.yml`, dbt variables, environment variables |
| [docs/environments.md](docs/environments.md) | Dev, test, UAT and prod: accounts, schemas, Snowflake setup, deployment |
| [docs/adding-a-table.md](docs/adding-a-table.md) | Adding a table, step by step |
| [docs/organisation.md](docs/organisation.md) | The organisation tree over `ODS_API`: models, rules, differences from ETL01 |
| [docs/e-referral.md](docs/e-referral.md) | e-Referral code lists and lists split into rows, from UKHD's EBSX tables |
| [docs/snomed.md](docs/snomed.md) | NHS Digital's SNOMED CT reporting model, transitive closure included, and ETL01's own SNOMED tables |
| [docs/ecds-etos.md](docs/ecds-etos.md) | The ECDS Technical Output Specification, a table per sheet |
| [docs/geography.md](docs/geography.md) | Census output areas, LSOAs and MSOAs, with MSOA names |
| [docs/dm-plus-d.md](docs/dm-plus-d.md) | DM+D products with their codes described and BNF codes |
| [docs/bnf.md](docs/bnf.md) | The BNF hierarchy: chapters to presentations |
| [docs/hrg.md](docs/hrg.md) | HRG trim points |
| [docs/read-codes.md](docs/read-codes.md) | Read v2 and CTV3 codes with terms, BNF chapters and parents |
| [docs/postcode.md](docs/postcode.md) | Postcodes with pseudo postcodes, districts and sectors; UKHFD's pseudo postcode lists |
| [docs/icd10-opcs4.md](docs/icd10-opcs4.md) | ICD-10 and OPCS-4 code lists |
| [docs/migration.md](docs/migration.md) | Moving from the ETL01 Dictionary service |
| [docs/open-questions.md](docs/open-questions.md) | Decisions still to make, and those made |
| [docs/feature-improvements.md](docs/feature-improvements.md) | Functionality to add or improve |
| [docs/cds-v6-3.md](docs/cds-v6-3.md) | The coded data elements of CDS v6-3 (SUS), and the tables that decode them |
| [docs/data-dictionary-elements.md](docs/data-dictionary-elements.md) | The coded data elements of MHSDS, MSDS and CSDS, and the tables that decode them |
| [docs/placeholders.md](docs/placeholders.md) | Values assumed until someone confirms them |

## Licence

[GNU Affero General Public License v3.0](LICENSE). The licence may change before outside
contributions are accepted ([docs/open-questions.md](docs/open-questions.md), Q6).
