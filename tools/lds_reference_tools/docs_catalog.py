"""Column types for the dbt docs site, from the DuckDB build of the integration tests.

The docs site is built without a warehouse, so dbt has no column types for it. The integration
tests build this project's models on DuckDB from synthetic data; their catalog has every built
model's column types, as DuckDB names them (docs/dbt-docs.md). Two ways to use them:

- `catalog_from_test_build`: a catalog for the classic site (dbt Core), which reads one.
- `add_types_to_yaml`: each described column's type written into the YAML as `data_type`, for
  the dbt v2 site, which reads types from there. Run only on a build's own copy of the project.

Only this project's models and seeds are taken, under their own ids. Sources are left out (their
synthetic stand-ins don't have UKHFD's types), and so are the test data's statistics, such as row
counts. Each table is shown where the project puts it, not where the test build did.
"""

from __future__ import annotations

from pathlib import Path

import yaml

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


def _column_types(test_catalog: dict) -> dict[tuple[str, str], dict[str, str]]:
    """(resource type, name) of this project's models and seeds: lower-case column name to type."""
    types = {}
    for unique_id, node in test_catalog["nodes"].items():
        kind, package, name = unique_id.split(".", 2)
        if package == PROJECT and kind in ("model", "seed"):
            types[(kind, name)] = {c.lower(): v["type"] for c, v in node["columns"].items()}
    return types


def add_types_to_yaml(project_dir: Path, test_catalog: dict) -> list[Path]:
    """Give each described column of this project's models and seeds its type from
    `test_catalog`, as `data_type`, unless it declares one. Returns the files changed.

    The files are rewritten without their comments or layout: run it on a build's copy only.
    """
    types = _column_types(test_catalog)
    changed = []
    for folder, key, kind in (("models", "models", "model"), ("seeds", "seeds", "seed")):
        for path in sorted((project_dir / folder).rglob("*.yml")):
            document = yaml.safe_load(path.read_text(encoding="utf-8"))
            if not isinstance(document, dict) or not document.get(key):
                continue
            added = False
            for entry in document[key]:
                columns = types.get((kind, entry.get("name")))
                if not columns:
                    continue
                for column in entry.get("columns") or []:
                    found = columns.get(str(column.get("name", "")).lower())
                    if found and "data_type" not in column:
                        column["data_type"] = found
                        added = True
            if added:
                path.write_text(
                    yaml.safe_dump(document, sort_keys=False, allow_unicode=True, width=1000),
                    encoding="utf-8",
                )
                changed.append(path)
    return changed
