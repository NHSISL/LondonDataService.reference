"""scripts/: the Snowflake setup SQL, deploy.sh's checks, and schema names per target.

None of these connects to Snowflake: the setup script only prints SQL, deploy.sh fails before dbt
runs, and `dbt ls` reads the project without a connection.
"""

import json
import os
import shutil
import subprocess
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parents[2]
SETUP = REPO / "scripts" / "snowflake-setup.sh"
DEPLOY = REPO / "scripts" / "deploy.sh"
SNOWFLAKE_VARS = ("SNOWFLAKE_", "LDS_REFERENCE_", "DBT_")


def run(*args: str, **env: str) -> subprocess.CompletedProcess:
    clean = {k: v for k, v in os.environ.items() if not k.startswith(SNOWFLAKE_VARS)}
    return subprocess.run(
        ["bash", *map(str, args)], capture_output=True, text=True, env={**clean, **env}, cwd=REPO
    )


def test_setup_sql_creates_database_warehouse_and_roles_and_grants_them():
    result = run(
        SETUP,
        "--database",
        "my_db",
        "--warehouse",
        "MY_WH",
        "--writer-role",
        "dev_role",
        "--reader-role",
        "ANALYST",
        "--reader-role",
        "AUDITOR",
    )
    assert result.returncode == 0, result.stderr
    sql = result.stdout
    for statement in (
        "CREATE DATABASE IF NOT EXISTS MY_DB",
        "CREATE WAREHOUSE IF NOT EXISTS MY_WH",
        "CREATE DATABASE ROLE IF NOT EXISTS MY_DB.READER",
        "CREATE DATABASE ROLE IF NOT EXISTS MY_DB.WRITER",
        "GRANT DATABASE ROLE MY_DB.READER TO DATABASE ROLE MY_DB.WRITER;",
        "GRANT CREATE SCHEMA ON DATABASE MY_DB TO DATABASE ROLE MY_DB.WRITER;",
        "GRANT DATABASE ROLE MY_DB.WRITER TO ROLE DEV_ROLE;",
        "GRANT USAGE, MONITOR ON WAREHOUSE MY_WH TO ROLE DEV_ROLE;",
        "GRANT DATABASE ROLE MY_DB.READER TO ROLE ANALYST;",
        "GRANT DATABASE ROLE MY_DB.READER TO ROLE AUDITOR;",
        "GRANT SELECT ON FUTURE TABLES IN DATABASE MY_DB TO DATABASE ROLE MY_DB.READER;",
    ):
        assert statement in sql
    # Future grants need MANAGE GRANTS, so they come after the switch to SECURITYADMIN.
    assert sql.index("USE ROLE SYSADMIN;") < sql.index("USE ROLE SECURITYADMIN;")
    assert sql.index("USE ROLE SECURITYADMIN;") < sql.index("ON FUTURE TABLES")
    assert "IMPORTED PRIVILEGES" not in sql


def test_setup_sql_grants_the_share_to_writers_only_when_asked():
    result = run(
        SETUP,
        "--database",
        "D",
        "--warehouse",
        "W",
        "--writer-role",
        "R",
        "--reader-role",
        "A",
        "--ukhfd-database",
        "UKHFD",
    )
    assert "GRANT IMPORTED PRIVILEGES ON DATABASE UKHFD TO ROLE R;" in result.stdout
    assert "TO ROLE A;" not in result.stdout.split("IMPORTED")[1]


@pytest.mark.parametrize(
    ("args", "message"),
    [
        (["--warehouse", "W", "--writer-role", "R"], "--database is required"),
        (["--database", "D", "--writer-role", "R"], "--warehouse is required"),
        (["--database", "D", "--warehouse", "W"], "at least one --writer-role or --reader-role"),
        (
            ["--database", "D; DROP DATABASE X", "--warehouse", "W", "--writer-role", "R"],
            "not a plain identifier",
        ),
        (
            ["--database", '"quoted"', "--warehouse", "W", "--writer-role", "R"],
            "not a plain identifier",
        ),
        (["--database"], "--database needs a value"),
        (["--schema", "S"], "unknown option --schema"),
    ],
)
def test_setup_refuses_missing_or_unsafe_names(args, message):
    result = run(SETUP, *args)
    assert result.returncode == 2
    assert message in result.stderr
    assert result.stdout == ""


def test_setup_help():
    result = run(SETUP, "--help")
    assert result.returncode == 2
    assert "--database NAME" in result.stderr


@pytest.mark.parametrize(
    ("args", "message"),
    [
        ([], "--target is required"),
        (["--target"], "--target needs a value"),
        (["--target", "live"], "unknown target 'live'"),
        (["--target", "dev", "--force"], "unknown option --force"),
    ],
)
def test_deploy_refuses_bad_arguments(args, message):
    result = run(DEPLOY, *args)
    assert result.returncode == 2
    assert message in result.stderr


def test_deploy_names_every_missing_variable_before_running_anything():
    result = run(DEPLOY, "--target", "dev", "--dry-run", SNOWFLAKE_ACCOUNT="a")
    assert result.returncode == 2
    assert (
        "set SNOWFLAKE_USER SNOWFLAKE_ROLE SNOWFLAKE_WAREHOUSE LDS_REFERENCE_DATABASE "
        "for target dev"
    ) in result.stderr
    assert "deploy: target" not in result.stdout


def test_deploy_needs_a_private_key_for_deployed_targets():
    env = dict(
        SNOWFLAKE_ACCOUNT="a",
        SNOWFLAKE_USER="u",
        SNOWFLAKE_ROLE="r",
        SNOWFLAKE_WAREHOUSE="w",
        LDS_REFERENCE_DATABASE="d",
    )
    result = run(DEPLOY, "--target", "prod", "--dry-run", **env)
    assert result.returncode == 2
    assert "set SNOWFLAKE_PRIVATE_KEY_PATH for target prod" in result.stderr


def schemas(target: str, user: str) -> set[str]:
    env = dict(
        SNOWFLAKE_ACCOUNT="parse-only",
        SNOWFLAKE_USER=user,
        SNOWFLAKE_ROLE="r",
        SNOWFLAKE_WAREHOUSE="w",
        LDS_REFERENCE_DATABASE="d",
        SNOWFLAKE_PRIVATE_KEY_PATH="/no/key.p8",
        DO_NOT_TRACK="1",
    )
    clean = {k: v for k, v in os.environ.items() if not k.startswith(SNOWFLAKE_VARS)}
    result = subprocess.run(
        [
            "dbt",
            "--quiet",
            "--no-use-colors",
            "ls",
            "--profiles-dir",
            "profiles",
            "--target",
            target,
            "--resource-type",
            "model",
            "--output",
            "json",
            "--output-keys",
            "schema",
        ],
        capture_output=True,
        text=True,
        cwd=REPO,
        env={**clean, **env},
    )
    assert result.returncode == 0, result.stdout + result.stderr
    return {json.loads(line)["schema"] for line in result.stdout.splitlines()}


@pytest.mark.skipif(shutil.which("dbt") is None, reason="dbt is not installed")
def test_schemas_are_prefixed_in_dev_and_plain_in_deployed_targets():
    assert schemas("dev", "First.Last@example.org") == {"dbt_first_last_example_org_ukhd"}
    assert schemas("prod", "svc_lds_reference") == {"ukhd"}
