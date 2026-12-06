#!/usr/bin/env bash
# Build lds.reference in one environment (docs/environments.md).
#
#   scripts/deploy.sh --target dev|test|uat|prod [--dry-run]
#
# Reads every account-specific value from environment variables (docs/configuration.md). Checks
# the generated models are current, then runs `dbt build` (seeds, models and their tests). For
# test, uat and prod it first runs `dbt run-operation check_environment` (read-only).
# --dry-run checks the same and lists what would be built, without connecting to Snowflake
# (placeholder values for the variables are enough).
set -euo pipefail

targets=(dev test uat prod)

usage() {
    sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//' >&2
    exit 2
}

fail() {
    echo "deploy: $*" >&2
    exit 2
}

target=""
dry_run=false
while [[ $# -gt 0 ]]; do
    case $1 in
        --target)
            [[ $# -ge 2 ]] || fail "--target needs a value"
            target=$2
            shift 2
            ;;
        --dry-run)
            dry_run=true
            shift
            ;;
        -h | --help) usage ;;
        *) fail "unknown option $1 (see --help)" ;;
    esac
done

[[ -n $target ]] || fail "--target is required (${targets[*]})"
[[ " ${targets[*]} " == *" $target "* ]] || fail "unknown target '$target' (${targets[*]})"

required=(SNOWFLAKE_ACCOUNT SNOWFLAKE_USER SNOWFLAKE_ROLE SNOWFLAKE_WAREHOUSE LDS_REFERENCE_DATABASE)
[[ $target == dev ]] || required+=(SNOWFLAKE_PRIVATE_KEY_PATH)
missing=()
for name in "${required[@]}"; do
    [[ -n ${!name:-} ]] || missing+=("$name")
done
[[ ${#missing[@]} -eq 0 ]] || fail "set ${missing[*]} for target $target (docs/configuration.md)"

cd "$(dirname "$0")/.."
export DBT_PROFILES_DIR=profiles
dbt=(dbt --no-use-colors)

echo "deploy: target $target, database $LDS_REFERENCE_DATABASE, role $SNOWFLAKE_ROLE"
lds-reference generate --check
[[ -f packages.yml ]] && "${dbt[@]}" deps

if $dry_run; then
    "${dbt[@]}" parse --target "$target"
    echo "deploy: dry run; would build:"
    # The relations the build makes: a model's alias is its table's name (docs/design.md).
    "${dbt[@]}" --quiet ls --target "$target" --resource-type seed model \
        --output json --output-keys "database schema alias" |
        python -c 'import json, sys; [print("  {database}.{schema}.{alias}".format(**json.loads(line))) for line in sys.stdin]'
    echo "deploy: dry run; not run: dbt build --target $target"
    exit 0
fi

# Deployed environments are set up by scripts/snowflake-setup.sh; check before building.
# (A dev database, ours or a consumer's, may be set up differently.)
[[ $target == dev ]] || "${dbt[@]}" run-operation check_environment --target "$target"
"${dbt[@]}" build --target "$target"
