"""Checks on the hand-written docs."""

import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
DOCS = sorted([*ROOT.glob("*.md"), *(ROOT / "docs").glob("**/*.md")])


def _cells(line: str) -> int:
    """Count a table row's cells, ignoring escaped pipes and pipes in code spans."""
    text = re.sub(r"`[^`]*`", "", line.strip()).replace(r"\|", "")
    return text.strip("|").count("|") + 1


def _tables(text: str):
    """Yield (header line number, header cells, rows) for each Markdown table."""
    lines = text.splitlines()
    i = 0
    while i < len(lines):
        if (
            lines[i].lstrip().startswith("|")
            and i + 1 < len(lines)
            and re.fullmatch(r"\s*\|?[\s:|-]+\|?\s*", lines[i + 1])
        ):
            start, width = i + 1, _cells(lines[i])
            i += 2
            rows = []
            while i < len(lines) and lines[i].lstrip().startswith("|"):
                rows.append((i + 1, lines[i]))
                i += 1
            yield start, width, rows
        else:
            i += 1


@pytest.mark.parametrize("path", DOCS, ids=lambda p: str(p.relative_to(ROOT)))
def test_table_rows_match_their_header(path):
    bad = [
        f"line {n}: {_cells(row)} cells, header has {width}"
        for _, width, rows in _tables(path.read_text(encoding="utf-8"))
        for n, row in rows
        if _cells(row) != width
    ]
    assert not bad, bad


def test_open_questions_keeps_its_resolved_decisions():
    text = (ROOT / "docs" / "open-questions.md").read_text(encoding="utf-8")
    assert "\n## Resolved\n" in text
    resolved = text.split("\n## Resolved\n", 1)[1]
    # Decisions recorded before the ETL01 custom models must stay on record.
    for decision in ("Q3:", "Q5:", "Q7:", "Q16:", "Q19:", "Surrogate keys"):
        assert decision in resolved, decision
