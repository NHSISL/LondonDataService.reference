# The dbt docs site

The models' dbt docs are published to GitHub Pages:
<https://nhsisl.github.io/LondonDataService.reference/>. It shows every model, source, seed and
test with its description, columns, SQL and lineage graph.

## How it is built

The `docs` workflow ([`.github/workflows/docs.yml`](../.github/workflows/docs.yml)) builds the
site with dbt v2 (the Fusion engine), a pinned release (`DBT_V2_VERSION`), and publishes it on
every push to `main`. Development and CI stay on dbt Core; only this workflow uses v2 (the whole
project on v2 is issue [#16](https://github.com/NHSISL/LondonDataService.reference/issues/16)).
It runs without a warehouse and holds no secrets:

1. **Column types:** the integration tests are built on DuckDB from synthetic data (`dbt seed`,
   `dbt run`, `dbt docs generate` in `integration_tests/`, with dbt Core), and
   `lds-reference docs-types` writes each described column's type from their catalog into the
   run's copy of the model and seed YAML, as `data_type`. Nothing is committed, and a column
   that already declares a type keeps it.
2. `dbt compile --write-index --static-analysis off`, with placeholder connection values.
3. `dbt docs generate --no-compile --output-dir site`: an `index.html`, the app's files, and the
   project as parquet files (`info_schema/v1/`).
4. The `dbt_rt` tables, which hold the run's own details (arguments, target, git commit, query
   log), are emptied, keeping their columns so the site loads. The other tables hold only
   environment variable names, the project's `vars`, and the git commit and branch.
5. A check fails the build if the site has no column types, mentions the runner or the
   placeholder account, or links its own files from the site root (Pages serves it under
   `/LondonDataService.reference/`).

On a pull request that changes the workflow, it builds without deploying.

What the v2 site lacks:

- **Snowflake's column types:** the types are DuckDB's names for them (`VARCHAR`, `BIGINT`,
  `DOUBLE`), not Snowflake's (`VARCHAR(16777216)`, `NUMBER(38,0)`, `FLOAT`). Models the
  integration tests don't build (generated models without synthetic data) and sources have no
  types, except source columns whose types the generator declares from UKHFD's metadata. Declaring
  each column's Snowflake type in the YAML
  ([#18](https://github.com/NHSISL/LondonDataService.reference/issues/18)) gives real types.
- **Column-level lineage:** it needs `--static-analysis strict`, which signs in to the warehouse
  to read source schemas.
- **Row counts** and **account-specific names**, as the classic site: models are shown in the
  placeholder database `REFERENCE_DB`, sources in `UKHFD`. No data is in it.

To look at a v2 build without publishing it, download the `github-pages` artifact from a pull
request's `docs` run, unzip it, run `python -m http.server` in its folder and open
<http://localhost:8000>. Opened from disk, `index.html` is a blank page: it loads its data over
HTTP.

## Going back to the classic site

If the v2 site fails, run `docs-v1` from `main` (Actions, docs-v1, Run workflow): it publishes the
classic site in its place, until the next push to `main` publishes v2 again. To go back for good,
give `docs-v1.yml` the `push` trigger and remove `docs.yml`.

## The classic site (fallback)

The `docs-v1` workflow ([`.github/workflows/docs-v1.yml`](../.github/workflows/docs-v1.yml))
builds the classic dbt docs site with dbt Core, using
[`scripts/build-docs.sh`](../scripts/build-docs.sh). The script builds the site (`index.html`,
`manifest.json` and `catalog.json`) without a Snowflake connection. It parses the project with placeholder
connection values, as CI's parse step does, then runs
`dbt docs generate --no-compile --empty-catalog`.

**Column types** come from the integration tests' DuckDB build, from synthetic data: `dbt docs
generate` in `integration_tests/` writes their catalog, and `lds-reference docs-catalog` takes
this project's models and seeds from it. So:

- the types are **DuckDB's names** for them (`VARCHAR`, `BIGINT`, `DOUBLE`), not Snowflake's
  (`VARCHAR(16777216)`, `NUMBER(38,0)`, `FLOAT`); declaring each column's Snowflake type is
  issue [#18](https://github.com/NHSISL/LondonDataService.reference/issues/18);
- models the integration tests don't build (generated models without synthetic data) and
  sources have no types;
- the test data's statistics, such as row counts, are left out.

The site also has no:

- **row counts:** they come from a warehouse catalog;
- **compiled SQL:** the SQL as written is shown;
- **account-specific names:** models are shown in the placeholder database `REFERENCE_DB`, and
  sources in `UKHFD` (the share's default name, `LDS_REFERENCE_UKHFD_DATABASE`). No data is in
  it: only what the repository already holds.

To build it locally (writes `site/`, ignored by git), with types:

```bash
(cd integration_tests && dbt deps && dbt seed --profiles-dir . && dbt run --profiles-dir . && dbt docs generate --profiles-dir .)
scripts/build-docs.sh --types-from integration_tests/target/catalog.json
```

Without `--types-from`, the site has no column types. Open it through a web server
(`python -m http.server` in `site/`), not as a file: the page loads `manifest.json` and
`catalog.json`.

## Publishing

The site always shows `main`; once there are releases, it could be built from the latest release
tag instead. The `docs` workflow can also be run by hand (Actions, docs, Run workflow).

Once per repository, an admin sets Settings, Pages, Source to **GitHub Actions**. Until then the
workflow's deploy job fails.
