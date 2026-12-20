# The dbt docs site

The models' dbt docs are published to GitHub Pages:
<https://nhsisl.github.io/LondonDataService.reference/>. It shows every model, source, seed and
test with its description, columns, SQL and lineage graph.

## How it is built

[`scripts/build-docs.sh`](../scripts/build-docs.sh) builds the site (`index.html`, `manifest.json`
and `catalog.json`) without a Snowflake connection. It parses the project with placeholder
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

The `docs` workflow ([`.github/workflows/docs.yml`](../.github/workflows/docs.yml)) builds and
publishes the site on every push to `main`, and can be run by hand (Actions, docs, Run workflow).
It never runs on pull requests and holds no secrets. The site always shows `main`; once there are
releases, it could be built from the latest release tag instead.

Once per repository, an admin sets Settings, Pages, Source to **GitHub Actions**. Until then the
workflow's deploy job fails.
