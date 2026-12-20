"""Column types for the dbt docs site, from the DuckDB build of the integration tests.

The docs site is built without a warehouse, so dbt writes an empty catalog and the site shows no
column types. The integration tests build this project's models on DuckDB from synthetic data;
their catalog has every built model's column types, as DuckDB names them (docs/dbt-docs.md).

Only this project's models and seeds are taken, under their own ids. Sources are left out (their
synthetic stand-ins don't have UKHFD's types), and so are the test data's statistics, such as row
counts. Each table is shown where the project puts it, not where the test build did.
"""

from __future__ import annotations

PROJECT = "lds_reference"


def catalog_from_test_build(test_catalog: dict, manifest: dict) -> dict:
    """A catalog for the docs: `test_catalog`'s column types for `manifest`'s models and seeds."""
    nodes = {}
    for unique_id, node in manifest["nodes"].items():
        if node["resource_type"] not in ("model", "seed") or node["package_name"] != PROJECT:
            continue
        built = test_catalog["nodes"].get(unique_id)
        if built is None:
            continue
        nodes[unique_id] = {
            "metadata": {
                "type": "VIEW" if node["config"].get("materialized") == "view" else "BASE TABLE",
                "database": node["database"],
                "schema": node["schema"],
                "name": node["alias"],
                "comment": None,
                "owner": None,
            },
            "columns": {
                name: {
                    "type": column["type"],
                    "index": column["index"],
                    "name": column["name"],
                    "comment": None,
                }
                for name, column in built["columns"].items()
            },
            "stats": {},
            "unique_id": unique_id,
        }
    return {
        "metadata": test_catalog["metadata"],
        "nodes": nodes,
        "sources": {},
        "errors": None,
    }
