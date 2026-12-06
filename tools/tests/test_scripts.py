"""scripts/: the Snowflake setup SQL, deploy.sh's checks, and schema names per target.

None of these connects to Snowflake: the setup script only prints SQL, deploy.sh fails before dbt
runs, and `dbt ls` reads the project without a connection.
"""

import json
import os
import re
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
        (["--writer-role", "R"], "give --database, or set LDS_REFERENCE_DATABASE"),
        (
            ["--database", "D", "--warehouse-size", "HUGE", "--writer-role", "R"],
            "'HUGE' is not a warehouse size",
        ),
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


def test_setup_names_the_warehouse_after_the_database_and_its_size():
    sql = run(SETUP, "--database", "D_TEST", "--writer-role", "R").stdout
    assert "CREATE WAREHOUSE IF NOT EXISTS D_TEST_WH_XS\n    WAREHOUSE_SIZE = XSMALL" in sql
    sql = run(SETUP, "--database", "D", "--warehouse-size", "xxlarge", "--writer-role", "R").stdout
    assert "CREATE WAREHOUSE IF NOT EXISTS D_WH_2XL\n    WAREHOUSE_SIZE = XXLARGE" in sql
    # The first line repeats every choice, so the SQL can be made again.
    assert sql.startswith(
        "-- Made by: scripts/snowflake-setup.sh --database D --warehouse-size XXLARGE "
        "--warehouse D_WH_2XL --writer-role R\n"
    )


def test_setup_defaults_to_the_environment_in_dot_env():
    result = run(
        SETUP,
        LDS_REFERENCE_DATABASE="my_db",
        SNOWFLAKE_ROLE="dev_role",
        SNOWFLAKE_WAREHOUSE="MY_DB_WH_XS",
    )
    assert result.returncode == 0, result.stderr
    assert "CREATE DATABASE IF NOT EXISTS MY_DB" in result.stdout
    assert "CREATE WAREHOUSE IF NOT EXISTS MY_DB_WH_XS" in result.stdout
    assert "GRANT DATABASE ROLE MY_DB.WRITER TO ROLE DEV_ROLE;" in result.stdout
    assert result.stderr == ""


def test_setup_says_when_dot_env_names_another_warehouse():
    result = run(
        SETUP, LDS_REFERENCE_DATABASE="D", SNOWFLAKE_ROLE="R", SNOWFLAKE_WAREHOUSE="OLD_WH"
    )
    assert "makes warehouse D_WH_XS, but SNOWFLAKE_WAREHOUSE is OLD_WH" in result.stderr


def test_setup_never_gives_dot_env_role_another_database():
    env = dict(LDS_REFERENCE_DATABASE="D", SNOWFLAKE_ROLE="DEV_ROLE")
    result = run(SETUP, "--database", "D_TEST", **env)
    assert result.returncode == 2
    assert "at least one --writer-role or --reader-role" in result.stderr
    # Roles given on the command line replace .env's.
    sql = run(SETUP, "--reader-role", "ANALYST", **env).stdout
    assert "TO ROLE ANALYST;" in sql
    assert "DEV_ROLE" not in sql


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


def schemas(target: str, user: str, **extra: str) -> set[str]:
    env = dict(
        SNOWFLAKE_ACCOUNT="parse-only",
        SNOWFLAKE_USER=user,
        SNOWFLAKE_ROLE="r",
        SNOWFLAKE_WAREHOUSE="w",
        LDS_REFERENCE_DATABASE="d",
        SNOWFLAKE_PRIVATE_KEY_PATH="/no/key.p8",
        DO_NOT_TRACK="1",
        **extra,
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
def test_schemas_are_plain_in_every_target_unless_dev_opts_in_to_prefixes():
    # Engineers each have their own database (a clone), so dev uses the same names as prod.
    deployed = schemas("prod", "svc_lds_reference")
    assert {"ukhd__data_dictionary", "ukhd__ods", "organisation"} <= deployed
    assert schemas("dev", "First.Last@example.org") == deployed
    assert schemas("dev", "u", LDS_REFERENCE_PREFIX_SCHEMAS="false") == deployed
    # Opting in (engineers sharing one database) prefixes dev's schemas with the target schema.
    assert schemas("dev", "First.Last@example.org", LDS_REFERENCE_PREFIX_SCHEMAS="true") == {
        f"dbt_first_last_example_org_{schema}" for schema in deployed
    }
    # Never in a deployed target, whatever the environment says.
    assert schemas("prod", "svc", LDS_REFERENCE_PREFIX_SCHEMAS="true") == deployed


def test_env_example_lists_every_variable_the_code_reads():
    sources = [REPO / "profiles" / "profiles.yml", REPO / "dbt_project.yml"]
    sources += [
        *(REPO / "scripts").glob("*.sh"),
        *(REPO / "tools" / "lds_reference_tools").glob("*.py"),
    ]
    read = set()
    for path in sources:
        read |= set(
            re.findall(r"\b(?:SNOWFLAKE|LDS_REFERENCE)_[A-Z_]*[A-Z]\b", path.read_text("utf-8"))
        )
    listed = set(re.findall(r"^#? ?([A-Z_]+)=", (REPO / ".env.example").read_text("utf-8"), re.M))
    assert read, "found no variables: has the code moved?"
    assert read <= listed, f"add to .env.example: {sorted(read - listed)}"


@pytest.mark.skipif(shutil.which("dbt") is None, reason="dbt is not installed")
def test_an_empty_database_variable_fails_before_anything_reaches_snowflake():
    # dbt takes an empty variable as a value, so Snowflake used to see `show objects in .dbt_..`.
    env = dict(
        SNOWFLAKE_ACCOUNT="parse-only",
        SNOWFLAKE_USER="u",
        SNOWFLAKE_ROLE="r",
        SNOWFLAKE_WAREHOUSE="w",
        LDS_REFERENCE_DATABASE="",
        DO_NOT_TRACK="1",
    )
    clean = {k: v for k, v in os.environ.items() if not k.startswith(SNOWFLAKE_VARS)}
    result = subprocess.run(
        ["dbt", "--no-use-colors", "parse", "--profiles-dir", "profiles", "--target", "dev"],
        capture_output=True,
        text=True,
        cwd=REPO,
        env={**clean, **env},
    )
    assert result.returncode != 0
    assert "LDS_REFERENCE_DATABASE is empty" in result.stdout + result.stderr


def source_databases(**env: str) -> set[str]:
    base = dict(
        SNOWFLAKE_ACCOUNT="parse-only",
        SNOWFLAKE_USER="u",
        SNOWFLAKE_ROLE="r",
        SNOWFLAKE_WAREHOUSE="w",
        LDS_REFERENCE_DATABASE="d",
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
            "--resource-type",
            "source",
            "--output",
            "json",
            "--output-keys",
            "database",
        ],
        capture_output=True,
        text=True,
        cwd=REPO,
        env={**clean, **base, **env},
    )
    assert result.returncode == 0, result.stdout + result.stderr
    return {json.loads(line)["database"] for line in result.stdout.splitlines()}


@pytest.mark.skipif(shutil.which("dbt") is None, reason="dbt is not installed")
def test_sources_read_the_share_database_named_by_the_environment():
    # A var holding `{{ env_var(...) }}` reached Snowflake as that text (dbt renders it once).
    assert source_databases() == {"UKHFD"}
    assert source_databases(LDS_REFERENCE_UKHFD_DATABASE="UKHFD_TEST") == {"UKHFD_TEST"}
    assert source_databases(LDS_REFERENCE_UKHFD_DATABASE="") == {"UKHFD"}


@pytest.mark.skipif(shutil.which("dbt") is None, reason="dbt is not installed")
def test_no_table_repeats_its_schema_name():
    # `ukhd__data_dictionary.example`, `organisation.edge`, `lookups.hosted_provider`: never
    # `organisation.organisation__edge`.
    env = dict(
        SNOWFLAKE_ACCOUNT="parse-only",
        SNOWFLAKE_USER="u",
        SNOWFLAKE_ROLE="r",
        SNOWFLAKE_WAREHOUSE="w",
        LDS_REFERENCE_DATABASE="d",
        DO_NOT_TRACK="1",
        SNOWFLAKE_PRIVATE_KEY_PATH="/no/key.p8",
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
            "prod",
            "--resource-type",
            "model",
            "seed",
            "--output",
            "json",
            "--output-keys",
            "name schema alias",
        ],
        capture_output=True,
        text=True,
        cwd=REPO,
        env={**clean, **env},
    )
    assert result.returncode == 0, result.stdout + result.stderr
    nodes = [json.loads(line) for line in result.stdout.splitlines()]
    relations = [(n["schema"], n["alias"]) for n in nodes]
    assert len(relations) == len(set(relations))
    assert {schema for schema, _ in relations} >= {"organisation", "lookups"}
    repeats = [f"{s}.{a}" for s, a in relations if a.startswith(s.split("__")[-1] + "__")]
    assert not repeats, f"tables named with their schema's name: {repeats[:5]}"


@pytest.mark.skipif(
    shutil.which("dbt") is None or shutil.which("lds-reference") is None,
    reason="dbt or lds-reference is not installed",
)
def test_deploy_dry_run_lists_the_tables_the_build_makes():
    env = dict(
        SNOWFLAKE_ACCOUNT="parse-only",
        SNOWFLAKE_USER="u",
        SNOWFLAKE_ROLE="r",
        SNOWFLAKE_WAREHOUSE="w",
        LDS_REFERENCE_DATABASE="D",
        DO_NOT_TRACK="1",
        SNOWFLAKE_PRIVATE_KEY_PATH="/no/key.p8",
    )
    result = run(DEPLOY, "--target", "prod", "--dry-run", **env)
    assert result.returncode == 0, result.stdout + result.stderr
    listed = [line.strip() for line in result.stdout.splitlines() if line.startswith("  D.")]
    assert "D.organisation.edge" in listed
    assert "D.lookups.hosted_provider" in listed
    assert "D.ukhd__ods_api.concept" in listed
    assert not [t for t in listed if "organisation__" in t or "lookups__" in t]
