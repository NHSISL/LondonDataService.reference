"""Rules for the hand-written models that the DuckDB integration tests can't check."""

import re
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parents[2]
HAND_WRITTEN = sorted((REPO / "models" / "organisation").glob("*.sql")) + [
    REPO / "macros" / "organisation.sql"
]


@pytest.mark.parametrize("path", HAND_WRITTEN, ids=lambda p: p.name)
def test_filters_use_joins_not_subqueries(path):
    # Snowflake can't run some subqueries DuckDB can (a subquery inside a correlated `not exists`
    # failed with "Unsupported subquery type cannot be evaluated"), so filter with joins. A `(`
    # followed by `select` is only allowed where it starts a CTE (`name as (`).
    sql = re.sub(r"\{#.*?#\}|--[^\n]*", "", path.read_text("utf-8"), flags=re.S)
    subqueries = [
        m.group(0)
        for m in re.finditer(r"(\w+)?\s*\(\s*select\b", sql, flags=re.I)
        if (m.group(1) or "").lower() != "as"
    ]
    assert not subqueries, f"{path.name}: use a join instead of {subqueries}"
    assert not re.search(r"\bexists\b", sql, flags=re.I), f"{path.name}: use a join, not exists"
