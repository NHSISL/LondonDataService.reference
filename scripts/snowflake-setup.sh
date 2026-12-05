#!/usr/bin/env bash
# Print the SQL that sets up one lds.reference environment in a Snowflake account: its database,
# warehouse and database roles, and grants to account roles. Never connects to Snowflake: review
# the output, then run it in Snowsight or SnowSQL as a user who can use SYSADMIN and SECURITYADMIN.
# See docs/environments.md.
#
#   scripts/snowflake-setup.sh --database NAME --warehouse NAME \
#       [--writer-role ROLE]... [--reader-role ROLE]... [--warehouse-size SIZE] \
#       [--ukhfd-database NAME] > exports/setup.sql
#
# Names are passed on the command line, never committed (they are account-specific).
set -euo pipefail

usage() {
    sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//' >&2
    exit 2
}

fail() {
    echo "snowflake-setup: $*" >&2
    exit 2
}

# Unquoted Snowflake identifiers only, so a name can't change the statement it's put in.
identifier() {
    [[ $2 =~ ^[A-Za-z_][A-Za-z0-9_$]*$ ]] || fail "$1 '$2' is not a plain identifier (letters, digits, _ and \$)"
    printf '%s' "${2^^}"
}

database=""
warehouse=""
size="XSMALL"
ukhfd=""
writers=()
readers=()

while [[ $# -gt 0 ]]; do
    [[ $1 == -h || $1 == --help ]] && usage
    [[ $# -ge 2 ]] || fail "$1 needs a value"
    case $1 in
        --database) database=$(identifier "$1" "$2") ;;
        --warehouse) warehouse=$(identifier "$1" "$2") ;;
        --warehouse-size) size=$(identifier "$1" "$2") ;;
        --ukhfd-database) ukhfd=$(identifier "$1" "$2") ;;
        --writer-role) writers+=("$(identifier "$1" "$2")") ;;
        --reader-role) readers+=("$(identifier "$1" "$2")") ;;
        *) fail "unknown option $1 (see --help)" ;;
    esac
    shift 2
done

[[ -n $database ]] || fail "--database is required"
[[ -n $warehouse ]] || fail "--warehouse is required"
[[ ${#writers[@]} -gt 0 || ${#readers[@]} -gt 0 ]] || fail "give at least one --writer-role or --reader-role"

reader="$database.READER"
writer="$database.WRITER"
args=(--database "$database" --warehouse "$warehouse")
for role in "${writers[@]}"; do args+=(--writer-role "$role"); done
for role in "${readers[@]}"; do args+=(--reader-role "$role"); done

cat <<SQL
-- Made by: scripts/snowflake-setup.sh ${args[*]}
-- Sets up one lds.reference environment (docs/environments.md). Safe to run again.
-- Review it, then run it as a user who can use SYSADMIN and SECURITYADMIN.

-- 1. Database, warehouse and database roles (owned by SYSADMIN) -----------------------------
USE ROLE SYSADMIN;

CREATE DATABASE IF NOT EXISTS $database
    COMMENT = 'lds.reference: reference data models (github.com/NHSISL/LondonDataService.reference)';

CREATE WAREHOUSE IF NOT EXISTS $warehouse
    WAREHOUSE_SIZE = $size
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    COMMENT = 'lds.reference builds';

-- READER reads every schema and table; WRITER also creates schemas (dbt creates the rest).
CREATE DATABASE ROLE IF NOT EXISTS $reader
    COMMENT = 'Read lds.reference models';
CREATE DATABASE ROLE IF NOT EXISTS $writer
    COMMENT = 'Build lds.reference models (dbt)';
GRANT DATABASE ROLE $reader TO DATABASE ROLE $writer;

GRANT USAGE ON DATABASE $database TO DATABASE ROLE $reader;
GRANT USAGE ON ALL SCHEMAS IN DATABASE $database TO DATABASE ROLE $reader;
GRANT SELECT ON ALL TABLES IN DATABASE $database TO DATABASE ROLE $reader;
GRANT SELECT ON ALL VIEWS IN DATABASE $database TO DATABASE ROLE $reader;
GRANT CREATE SCHEMA ON DATABASE $database TO DATABASE ROLE $writer;

-- 2. Give the database roles, and the warehouse, to account roles ------------------------------
SQL

for role in "${writers[@]}"; do
    cat <<SQL
GRANT DATABASE ROLE $writer TO ROLE $role;
GRANT USAGE, MONITOR ON WAREHOUSE $warehouse TO ROLE $role;
SQL
done
for role in "${readers[@]}"; do
    cat <<SQL
GRANT DATABASE ROLE $reader TO ROLE $role;
GRANT USAGE ON WAREHOUSE $warehouse TO ROLE $role;
SQL
done

cat <<SQL

-- 3. Schemas and tables dbt makes later (future grants need MANAGE GRANTS) --------------------
USE ROLE SECURITYADMIN;

GRANT USAGE ON FUTURE SCHEMAS IN DATABASE $database TO DATABASE ROLE $reader;
GRANT SELECT ON FUTURE TABLES IN DATABASE $database TO DATABASE ROLE $reader;
GRANT SELECT ON FUTURE VIEWS IN DATABASE $database TO DATABASE ROLE $reader;
SQL

if [[ -n $ukhfd ]]; then
    cat <<SQL

-- 4. Read the UKHFD share (as the role that owns the mounted share database) -----------------
USE ROLE ACCOUNTADMIN;
SQL
    for role in "${writers[@]}"; do
        echo "GRANT IMPORTED PRIVILEGES ON DATABASE $ukhfd TO ROLE $role;"
    done
fi
