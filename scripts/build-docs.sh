#!/usr/bin/env bash
# Build the dbt docs site (docs/dbt-docs.md).
#
#   scripts/build-docs.sh [--types-from CATALOG] [output-dir]   (default: site/ in the repository)
#
# Needs no Snowflake connection: it parses the project with placeholder connection values, as CI's
# parse step does, so the site has descriptions, columns, tests, SQL and lineage but no row counts.
# Column types come from --types-from, the catalog.json of the integration tests' DuckDB build
# (`dbt docs generate` in integration_tests/): DuckDB's names for them. Without it there are none.
# It never shows account-specific names: models are shown in the placeholder database
# REFERENCE_DB, sources in UKHFD.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
types_from=""
if [[ "${1:-}" == "--types-from" ]]; then
    types_from="${2:?--types-from needs a catalog.json}"
    [[ "$types_from" = /* ]] || types_from="$PWD/$types_from"
    shift 2
fi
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
# `--no-compile` writes no manifest, so parse first.
dbt parse --profiles-dir profiles --target-path "$target"
dbt docs generate --profiles-dir profiles --target-path "$target" --no-compile --empty-catalog

mkdir -p "$out"
cp "$target/index.html" "$target/manifest.json" "$out/"
if [[ -n "$types_from" ]]; then
    lds-reference docs-catalog --test-catalog "$types_from" --manifest "$target/manifest.json" \
        --output "$out/catalog.json"
else
    cp "$target/catalog.json" "$out/"
fi
echo "dbt docs written to $out"
