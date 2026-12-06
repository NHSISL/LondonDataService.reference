"""macros/check_environment.sql, rendered with canned Snowflake answers.

The macro only runs against Snowflake, so these tests stand in for it: each query the macro runs
gets the answer Snowflake would give for the case.
"""

from dataclasses import dataclass
from pathlib import Path

import jinja2
import pytest

REPO = Path(__file__).resolve().parents[2]


@dataclass
class Result:
    rows: list


class CompilerError(Exception):
    pass


GOOD = {
    "select current_user()": [("SVC", "DEPLOYER", "WH_XS", "DB")],
    "show database roles": [{"name": "READER"}, {"name": "WRITER"}],
    # As Snowflake answers (checked on a real account): the function takes a database role's
    # bare name, in the current database; a qualified name is FALSE even when the role has it.
    "select is_database_role_in_session('WRITER')": [(True,)],
    "select is_database_role_in_session('DB.WRITER')": [(False,)],
    "show databases like 'UKHFD'": [{"name": "UKHFD"}],
    "show schemas in database UKHFD": [{"name": "Release_Details"}, {"name": "ODS"}],
    # The build's schemas and tables that already exist, and who owns them (a clone keeps its
    # owners). dbt replaces a table by making it again: that needs the table's owner, and USAGE
    # and CREATE TABLE on the schema, not the schema's owner.
    # An owner is an account role or a database role (`owner_role_type`).
    "show schemas in database DB": [
        {"name": "UKHD", "owner": "DEPLOYER", "owner_role_type": "ROLE"},
        {"name": "ORGANISATION", "owner": "ADMIN", "owner_role_type": "ROLE"},  # administered
        {"name": "LOOKUPS", "owner": "DEPLOYER", "owner_role_type": "ROLE"},
        {"name": "SOMEONE_ELSES", "owner": "STRANGER", "owner_role_type": "ROLE"},
    ],
    "show tables in schema DB.UKHD": [
        {"name": "A_MODEL", "owner": "DEPLOYER", "owner_role_type": "ROLE"},
        {"name": "A2_MODEL", "owner": "WRITER", "owner_role_type": "DATABASE_ROLE"},
        {"name": "OLD_TABLE", "owner": "STRANGER", "owner_role_type": "ROLE"},  # not the build's
    ],
    "show tables in schema DB.ORGANISATION": [
        {"name": "B_MODEL", "owner": "PARENT_ROLE", "owner_role_type": "ROLE"}
    ],
    # A seed is reloaded with TRUNCATE and INSERT, which don't need its owner.
    "show tables in schema DB.LOOKUPS": [
        {"name": "C", "owner": "LOADER", "owner_role_type": "ROLE"}
    ],
    "select is_role_in_session('LOADER')": [(False,)],
    "select is_role_in_session('DEPLOYER')": [(True,)],
    "select is_role_in_session('PARENT_ROLE')": [(True,)],  # granted to the current role
    "select is_role_in_session('ADMIN')": [(False,)],
}

# The models and seeds dbt builds, as `graph.nodes` gives them (resolved names).
NODES = {
    "model.a": {"resource_type": "model", "database": "db", "schema": "ukhd", "alias": "a_model"},
    "model.a2": {"resource_type": "model", "database": "db", "schema": "ukhd", "alias": "a2_model"},
    "model.b": {
        "resource_type": "model",
        "database": "db",
        "schema": "organisation",
        "alias": "b_model",
    },
    "seed.c": {"resource_type": "seed", "database": "db", "schema": "lookups", "alias": "c"},
    "test.d": {"resource_type": "test", "database": "db", "schema": "someone_elses", "alias": "d"},
}


def check(answers: dict, target_name: str = "prod", target_type: str = "snowflake", environ=None):
    """Run the macro; return its log, or raise CompilerError with its message."""
    queries, log = [], []

    def run_query(sql):
        queries.append(sql)
        return Result(next(rows for start, rows in answers.items() if sql.startswith(start)))

    def raise_compiler_error(message):
        raise CompilerError(message)

    env = jinja2.Environment(extensions=["jinja2.ext.do"])
    source = (REPO / "macros" / "check_environment.sql").read_text(encoding="utf-8")
    schema_macro = (REPO / "macros" / "generate_schema_name.sql").read_text(encoding="utf-8")
    deployed = ["test", "uat", "prod"]
    target = {
        "type": target_type,
        "name": target_name,
        "database": "db",
        "warehouse": "wh_xs",
        "schema": "dbt_me",
    }
    names = {
        "target": target,
        "graph": {"nodes": NODES},
        # As in the root project: no `ukhfd_database` var, and the share's env variable unset.
        "var": lambda name, default=None: {"lds_reference_deployed_targets": deployed}.get(
            name, default
        ),
        "env_var": lambda name, default=None: (environ or {}).get(name, default),
    }
    schema_module = env.from_string(schema_macro).make_module(names)
    module = env.from_string(source).make_module(
        {
            **names,
            "run_query": run_query,
            "log": lambda message, info=False: log.append(message) or "",
            "exceptions": {"raise_compiler_error": raise_compiler_error},
            "generate_schema_name": schema_module.generate_schema_name,
        }
    )
    module.check_environment()
    return log, queries


def test_a_ready_environment_passes_and_says_where_models_go():
    log, queries = check(GOOD)
    assert log[-1] == "check_environment: ready to build"
    assert "  models build in schemas such as DB.UKHD" in log
    assert "select is_database_role_in_session('WRITER')" in queries
    assert not any(q.lower().startswith(("create", "grant", "drop", "alter")) for q in queries)


def test_dev_models_go_in_plain_schemas_unless_prefixes_are_opted_in():
    log, _ = check(GOOD, target_name="dev")
    assert "  models build in schemas such as DB.UKHD" in log
    log, _ = check(GOOD, target_name="dev", environ={"LDS_REFERENCE_PREFIX_SCHEMAS": "true"})
    assert "  models build in schemas such as DB.DBT_ME_UKHD" in log


@pytest.mark.parametrize(
    ("change", "problem"),
    [
        ({"select current_user()": [("SVC", "DEPLOYER", None, "DB")]}, "can't use warehouse wh_xs"),
        ({"show database roles": [{"name": "READER"}]}, "database DB has no database role WRITER"),
        ({"show database roles": []}, "has no database role READER or WRITER"),
        (
            {
                "select is_database_role_in_session('WRITER')": [(False,)],
                # (without the table WRITER owns, which would be a second problem)
                "show tables in schema DB.UKHD": [
                    {"name": "A_MODEL", "owner": "DEPLOYER", "owner_role_type": "ROLE"}
                ],
            },
            "role DEPLOYER doesn't have DB.WRITER",
        ),
        ({"show databases like 'UKHFD'": []}, "can't see the UKHFD share as database UKHFD"),
        ({"show schemas in database UKHFD": [{"name": "PUBLIC"}]}, "has no Release_Details schema"),
    ],
)
def test_each_problem_is_named(change, problem):
    with pytest.raises(CompilerError, match="found 1 problem") as error:
        check({**GOOD, **change})
    assert problem in str(error.value)


def test_every_problem_is_listed_and_checks_that_need_the_database_are_skipped():
    answers = {
        **GOOD,
        "select current_user()": [("ME", "R", None, None)],
        "show databases like 'UKHFD'": [],
    }
    with pytest.raises(CompilerError, match="found 3 problem") as error:
        check(answers)
    assert "can't use database DB" in str(error.value)


def test_only_checks_snowflake():
    with pytest.raises(CompilerError, match="checks a Snowflake target; ci is duckdb"):
        check(GOOD, target_name="ci", target_type="duckdb")


def test_the_tables_the_build_replaces_must_be_owned_by_a_role_in_session():
    log, queries = check(GOOD)
    assert "  ok: role DEPLOYER can replace the 3 tables the build makes that exist" in log
    assert log[-1] == "check_environment: ready to build"
    # Only the build's own schemas and tables: not a test's, nor other tables, nor ones that
    # don't exist yet.
    assert "select is_role_in_session('STRANGER')" not in queries
    # A role is looked up once, though it owns schemas and a table.
    assert queries.count("select is_role_in_session('DEPLOYER')") == 1
    # A database role owner is looked up as one, by its bare name.
    assert "select is_database_role_in_session('WRITER')" in queries
    assert "select is_role_in_session('WRITER')" not in queries


def test_a_database_role_owner_given_with_its_database_is_found():
    rows = [{"name": "A2_MODEL", "owner": "DB.WRITER", "owner_role_type": "DATABASE_ROLE"}]
    log, queries = check({**GOOD, "show tables in schema DB.UKHD": rows})
    assert log[-1] == "check_environment: ready to build"
    assert "select is_database_role_in_session('WRITER')" in queries


def test_a_seed_another_role_owns_is_a_warning_not_a_problem():
    log, _ = check(GOOD)
    assert (
        "  warning: seed DB.LOOKUPS.C is owned by role LOADER, which DEPLOYER doesn't have: the "
        "build reloads it with TRUNCATE and INSERT (not checked); --full-refresh, or a change to "
        "its columns, needs its owner"
    ) in log


def test_a_schema_another_role_owns_is_a_warning_not_a_problem():
    log, _ = check(GOOD)
    assert (
        "  warning: schema DB.ORGANISATION is owned by role ADMIN, which DEPLOYER doesn't have: "
        "the build needs USAGE and CREATE TABLE on it (not checked)"
    ) in log


def test_a_table_owned_by_another_role_is_a_problem():
    answers = {**GOOD, "select is_role_in_session('PARENT_ROLE')": [(False,)]}
    with pytest.raises(CompilerError, match="found 1 problem") as error:
        check(answers)
    assert (
        "table DB.ORGANISATION.B_MODEL is owned by role PARENT_ROLE, which DEPLOYER doesn't have, "
        "so dbt can't replace it" in str(error.value)
    )
