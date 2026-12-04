"""Output naming: snake_case names and the words they must not be."""

from __future__ import annotations

import re

# Words refused as unquoted output column names: Snowflake's reserved keywords, plus a few
# that DuckDB (the CI database) or common SQL also reserve. A refused name needs an entry in
# `column_renames` (config/ukhd.yml).
RESERVED = frozenset(
    """
    account all alter and any as asc between by case cast check column connect connection
    constraint create cross current current_date current_time current_timestamp current_user
    database default delete desc distinct drop else exists false following for from full grant
    group gscluster having ilike in increment inner insert intersect into is issue join lateral
    left like limit localtime localtimestamp minus natural not null of offset on or order
    organization qualify regexp revoke right rlike row rows sample schema select set some start
    table tablesample then to trigger true try_cast union unique update using values view when
    whenever where with
    """.split()  # noqa: SIM905 - easier to read and keep than a list
)

_ACRONYM_END = re.compile(r"([A-Z]+)([A-Z][a-z])")
_LOWER_TO_UPPER = re.compile(r"([a-z])([A-Z])")
_NOT_WORD = re.compile(r"[^0-9a-zA-Z]+")


def snake_case(name: str) -> str:
    """`Main_Code_Text` -> `main_code_text`, `personFamilyName` -> `person_family_name`.

    A run of capitals is one word (`HRGCode` -> `hrg_code`); digits stay with the word before
    them (`LSOA11CD` -> `lsoa11cd`).
    """
    text = _ACRONYM_END.sub(r"\1_\2", name.strip())
    text = _LOWER_TO_UPPER.sub(r"\1_\2", text)
    text = _NOT_WORD.sub("_", text)
    return text.strip("_").lower()


def strip_brackets(name: str) -> str:
    """The metadata views write SQL Server names: `[Unique_Column]` -> `Unique_Column`."""
    name = name.strip()
    if name.startswith("[") and name.endswith("]"):
        return name[1:-1]
    return name
