"""config/etl01_dictionary.yml: every ETL01 Dictionary table mapped, and no surrogate keys."""

import re
from pathlib import Path

import pytest
import yaml

REPO = Path(__file__).resolve().parents[2]
MAP = yaml.safe_load((REPO / "config" / "etl01_dictionary.yml").read_text(encoding="utf-8"))
MODELS = {path.stem for path in (REPO / "models").rglob("*.sql")}

# The inventory (INFORMATION_SCHEMA.COLUMNS, base tables, Dec 2026) has 288 tables.
INVENTORY_TABLES = 288
ACTIVE = {family_id: family["is_active"] for family_id, family in MAP["datasets"].items()}
OUTPUTS = {"SUS APC", "SUS OP", "MHSDS", "MSDS", "CSDS"}
DATA_SETS = {
    f"CDS v6-3 type {t}"
    for t in ("020", "120", "130", "140", "150", "160", "170", "180", "190", "200")
} | {
    "MHSDS",
    "MSDS",
    "CSDS",
}


def status(entry):
    """built, required (no model yet), undecided, inactive or not_required."""
    if "not_required" in entry:
        return "not_required"
    if entry.get("models"):
        return "built"
    active = [ACTIVE[family] for family in entry["used_by"]]
    if True in active:
        return "required"
    return "undecided" if None in active else "inactive"


def tables_in_doc_section(heading):
    text = (REPO / "docs" / "migration.md").read_text(encoding="utf-8")
    section = text.split(f"### {heading}\n", 1)[1].split("\n#", 1)[0]
    return set(re.findall(r"`([A-Za-z_+&-]+\.[A-Za-z0-9_/&]+)`", section))


def test_every_inventory_table_is_listed_once():
    names = [entry["table"] for entry in MAP["tables"]]
    assert len(names) == INVENTORY_TABLES
    assert len(set(names)) == len(names), "a table is listed twice"


@pytest.mark.parametrize("entry", MAP["tables"], ids=lambda entry: entry["table"])
def test_entry_is_not_required_or_used_by_datasets(entry):
    assert set(entry) <= {"table", "not_required", "used_by", "models", "note", "data_elements"}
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
    for element in entry.get("data_elements", []):
        assert element.strip() and element == element.upper(), element


def test_dataset_families():
    used = {family for entry in MAP["tables"] for family in entry.get("used_by", [])}
    for family_id, family in MAP["datasets"].items():
        assert family["name"].strip()
        assert family["is_active"] in (True, False, None), family_id
        assert set(family) <= {"name", "is_active", "evidence", "decided"}, family_id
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


def test_no_model_replaces_a_table_only_inactive_datasets_use():
    unused = [
        entry["table"]
        for entry in MAP["tables"]
        if entry.get("models") and all(ACTIVE[family] is False for family in entry["used_by"])
    ]
    assert not unused


@pytest.mark.parametrize(
    ("heading", "wanted"),
    [("Required, no model yet", "required"), ("Undecided, no model", "undecided")],
)
def test_migration_doc_lists_match_the_map(heading, wanted):
    in_map = {entry["table"] for entry in MAP["tables"] if status(entry) == wanted}
    assert tables_in_doc_section(heading) == in_map


def test_cds_doc_names_the_tables_that_decode_each_element():
    text = (REPO / "docs" / "cds-v6-3.md").read_text(encoding="utf-8")
    rows = [
        line.split(" | ") for line in text.splitlines() if line.startswith("| ") and "`" in line
    ]
    assert rows
    for row in rows:
        element = row[0].removeprefix("| ")
        in_doc = set(re.findall(r"`([A-Za-z_+&-]+\.[A-Za-z0-9_/&]+)`", row[-1]))
        in_map = {e["table"] for e in MAP["tables"] if element in e.get("data_elements", [])}
        assert in_doc == in_map, element


def test_data_dictionary_elements():
    elements = yaml.safe_load(
        (REPO / "config" / "data_dictionary_elements.yml").read_text(encoding="utf-8")
    )["elements"]
    names = [element["element"] for element in elements]
    decoded = {e for entry in MAP["tables"] for e in entry.get("data_elements", [])}
    assert len(set(names)) == len(names)
    for element in elements:
        assert set(element) <= {
            "element",
            "attribute",
            "data_sets",
            "outputs",
            "ukhd_table",
            "is_new",
            "note",
        }
        assert element.get("data_sets") or element.get("outputs"), element
        assert set(element.get("data_sets", [])) <= DATA_SETS, element
        assert set(element.get("outputs", [])) <= OUTPUTS, element
        if element.get("is_new"):
            assert element["element"] not in decoded, element
        table = element["ukhd_table"]
        assert table is None or re.fullmatch(r"Data_Dictionary\.[A-Za-z0-9_]+_SCD", table), element
    assert sum(1 for element in elements if element.get("is_new")) == 242
    cds = [e for e in elements if any(s.startswith("CDS") for s in e.get("data_sets", []))]
    assert sum(1 for element in cds if element.get("is_new")) == 44
    for element in elements:
        if element["ukhd_table"] is None and not element["element"].startswith("ANAESTHETIC "):
            assert element.get("note"), element
