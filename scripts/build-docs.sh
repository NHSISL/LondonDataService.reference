#!/usr/bin/env bash
# Build the dbt docs site (docs/dbt-docs.md) as one self-contained page.
#
#   scripts/build-docs.sh [output-dir]      (default: site/ in the repository)
#
# Needs no Snowflake connection: it parses the project with placeholder connection values, as CI's
# parse step does, and writes an empty catalog, so the site has descriptions, columns, tests, SQL
# and lineage but no column types or row counts. It never shows account-specific names: models
# are shown in the placeholder database REFERENCE_DB, sources in UKHFD.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
# A relative output folder is from where the script is run; the default is the repository's site/.
out="${1:-$root/site}"
[[ "$out" = /* ]] || out="$PWD/$out"
target="$(mktemp -d)"
trap 'rm -rf "$target"' EXIT

# Placeholders only: nothing here connects to an account.
export SNOWFLAKE_ACCOUNT=docs-only SNOWFLAKE_USER=docs SNOWFLAKE_ROLE=docs SNOWFLAKE_WAREHOUSE=docs
export LDS_REFERENCE_DATABASE=REFERENCE_DB LDS_REFERENCE_TARGET=dev
unset LDS_REFERENCE_UKHFD_DATABASE LDS_REFERENCE_PREFIX_SCHEMAS LDS_REFERENCE_SCHEMA
export DBT_SEND_ANONYMOUS_USAGE_STATS=false

cd "$root"
# `--no-compile` writes no manifest, so parse first; `--static` then embeds it in one page.
dbt parse --profiles-dir profiles --target-path "$target"
dbt docs generate --profiles-dir profiles --target-path "$target" \
    --no-compile --empty-catalog --static

mkdir -p "$out"
cp "$target/static_index.html" "$out/index.html"
echo "dbt docs written to $out/index.html"
