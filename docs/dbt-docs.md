# The dbt docs site

The models' dbt docs are published to GitHub Pages:
<https://nhsisl.github.io/LondonDataService.reference/>. It shows every model, source, seed and
test with its description, columns, SQL and lineage graph.

## How it is built

[`scripts/build-docs.sh`](../scripts/build-docs.sh) builds the site as one self-contained page,
without a Snowflake connection. It parses the project with placeholder connection values, as CI's
parse step does, then runs `dbt docs generate --no-compile --empty-catalog --static`. So the site
has no:

- **column types or row counts:** they come from a warehouse catalog;
- **compiled SQL:** the SQL as written is shown;
- **account-specific names:** models are shown in the placeholder database `REFERENCE_DB`, and
  sources in `UKHFD` (the share's default name, `LDS_REFERENCE_UKHFD_DATABASE`). No data is in
  it: only what the repository already holds.

To build it locally (writes `site/index.html`, ignored by git):

```bash
scripts/build-docs.sh
```

## Publishing

The `docs` workflow ([`.github/workflows/docs.yml`](../.github/workflows/docs.yml)) builds and
publishes the site on every push to `main`, and can be run by hand (Actions, docs, Run workflow).
It never runs on pull requests and holds no secrets. The site always shows `main`; once there are
releases, it could be built from the latest release tag instead.

Once per repository, an admin sets Settings, Pages, Source to **GitHub Actions**. Until then the
workflow's deploy job fails.
