"""config/etl01_dictionary.yml: every ETL01 Dictionary table mapped, and no surrogate keys."""

from pathlib import Path

import pytest
import yaml

REPO = Path(__file__).resolve().parents[2]
MAP = yaml.safe_load((REPO / "config" / "etl01_dictionary.yml").read_text(encoding="utf-8"))
MODELS = {path.stem for path in (REPO / "models").rglob("*.sql")}

# The inventory (INFORMATION_SCHEMA.COLUMNS, base tables, Dec 2026) has 288 tables.
INVENTORY_TABLES = 288


def test_every_inventory_table_is_listed_once():
    names = [entry["table"] for entry in MAP["tables"]]
    assert len(names) == INVENTORY_TABLES
    assert len(set(names)) == len(names), "a table is listed twice"


@pytest.mark.parametrize("entry", MAP["tables"], ids=lambda entry: entry["table"])
def test_entry_is_not_required_or_used_by_datasets(entry):
    assert set(entry) <= {"table", "not_required", "used_by", "models", "note"}
    assert ("not_required" in entry) != ("used_by" in entry), (
        "give either not_required (with the reason) or used_by"
    )
    if "not_required" in entry:
        assert entry["not_required"].strip()
        assert "models" not in entry
    else:
        assert entry["used_by"], "used_by names at least one dataset family"
        unknown = set(entry["used_by"]) - set(MAP["datasets"])
        assert not unknown, f"unknown dataset families {unknown}"
        missing = set(entry.get("models", [])) - MODELS
        assert not missing, f"no such models {missing}"


def test_dataset_families():
    used = {family for entry in MAP["tables"] for family in entry.get("used_by", [])}
    for family_id, family in MAP["datasets"].items():
        assert family["name"].strip()
        assert family["is_active"] in (True, False, None), family_id
        assert family_id in used, f"{family_id} is used by no table"


def test_no_model_has_a_surrogate_key():
    # Surrogate keys don't exist in the new build (owner, Dec 2026): models are keyed by codes.
    columns = []
    for path in (REPO / "models").rglob("*.yml"):
        for model in (yaml.safe_load(path.read_text(encoding="utf-8")) or {}).get("models", []):
            columns += [(model["name"], column["name"]) for column in model.get("columns", [])]
    assert columns
    surrogate = [(m, c) for m, c in columns if c.lower().startswith("sk_") or c.lower() == "sk"]
    assert not surrogate
