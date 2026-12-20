import json

from lds_reference_tools.cli import main
from lds_reference_tools.docs_catalog import catalog_from_test_build


def _manifest():
    def node(kind, name, materialized="table", package="lds_reference"):
        return {
            "resource_type": kind,
            "package_name": package,
            "database": "REFERENCE_DB",
            "schema": "snomed",
            "alias": name,
            "config": {"materialized": materialized},
        }

    return {
        "metadata": {"dbt_schema_version": "x"},
        "nodes": {
            "model.lds_reference.snomed__concept": node("model", "snomed__concept"),
            "model.lds_reference.snomed__view": node("model", "snomed__view", "view"),
            "model.lds_reference.not_in_test_build": node("model", "not_in_test_build"),
            "seed.lds_reference.lookups__role": node("seed", "lookups__role", "seed"),
            "test.lds_reference.unique_x": node("test", "unique_x", "test"),
        },
        "sources": {"source.lds_reference.ukhd__snomed.concept": {}},
    }


def _test_catalog():
    def table(columns):
        return {
            "metadata": {
                "type": "BASE TABLE",
                "schema": "s",
                "name": "n",
                "database": "integration",
            },
            "columns": {
                c: {"type": t, "index": i, "name": c, "comment": None}
                for i, (c, t) in enumerate(columns.items(), 1)
            },
            "stats": {"row_count": {"id": "row_count", "value": 7, "include": True}},
            "unique_id": None,
        }

    return {
        "metadata": {"dbt_schema_version": "y", "generated_at": "2026-12-20T00:00:00Z"},
        "nodes": {
            "model.lds_reference.snomed__concept": table(
                {"concept_id": "BIGINT", "term": "VARCHAR"}
            ),
            "model.lds_reference.snomed__view": table({"is_active": "BOOLEAN"}),
            "seed.lds_reference.lookups__role": table({"role_code": "VARCHAR"}),
            "model.lds_reference_integration_tests.example": table({"x": "INTEGER"}),
        },
        # Synthetic stand-ins: their types aren't UKHFD's.
        "sources": {"source.lds_reference.ukhd__snomed.concept": table({"Id": "BIGINT"})},
        "errors": None,
    }


def test_takes_column_types_for_this_projects_models_and_seeds():
    catalog = catalog_from_test_build(_test_catalog(), _manifest())

    assert sorted(catalog["nodes"]) == [
        "model.lds_reference.snomed__concept",
        "model.lds_reference.snomed__view",
        "seed.lds_reference.lookups__role",
    ]
    concept = catalog["nodes"]["model.lds_reference.snomed__concept"]
    assert {c: v["type"] for c, v in concept["columns"].items()} == {
        "concept_id": "BIGINT",
        "term": "VARCHAR",
    }
    assert catalog["sources"] == {}


def test_shows_the_relation_as_the_project_names_it_without_test_data_stats():
    catalog = catalog_from_test_build(_test_catalog(), _manifest())

    concept = catalog["nodes"]["model.lds_reference.snomed__concept"]
    assert concept["metadata"] == {
        "type": "BASE TABLE",
        "database": "REFERENCE_DB",
        "schema": "snomed",
        "name": "snomed__concept",
        "comment": None,
        "owner": None,
    }
    assert concept["stats"] == {}
    assert catalog["nodes"]["model.lds_reference.snomed__view"]["metadata"]["type"] == "VIEW"


def test_cli_writes_the_catalog(tmp_path):
    (tmp_path / "test_catalog.json").write_text(json.dumps(_test_catalog()))
    (tmp_path / "manifest.json").write_text(json.dumps(_manifest()))
    out = tmp_path / "site" / "catalog.json"

    code = main(
        [
            "docs-catalog",
            "--test-catalog",
            str(tmp_path / "test_catalog.json"),
            "--manifest",
            str(tmp_path / "manifest.json"),
            "--output",
            str(out),
        ]
    )

    assert code == 0
    assert len(json.loads(out.read_text())["nodes"]) == 3
