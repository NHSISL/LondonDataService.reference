"""Refreshing `metadata/ukhd.json` from UKHFD's `Release_Details` views.

The snapshot holds what the generator needs for each configured table: the share object it
reads, its columns, its business key, its description and licence. It also holds UKHFD's
list of renamed Data Dictionary tables. Refreshing needs the share (or CSV exports of the
views); generating from the snapshot needs nothing, so CI can check the generated files.
"""

from __future__ import annotations

import csv
import datetime as dt
import json
import os
import time
from collections.abc import Callable, Iterable, Mapping
from pathlib import Path
from typing import Protocol

from .config import Config, TableConfig
from .naming import strip_brackets

RELEASE_DETAILS_VIEWS = (
    "All_Available_Tables",
    "SCD_Business_Key_Columns",
    "ComputedColumnDefinitions",
    "Data_Dictionary_Table_Name_Changes",
    "Discontinued_Tables",
)
COLUMNS_VIEW = "COLUMNS"  # INFORMATION_SCHEMA.COLUMNS


class MetadataError(Exception):
    """The metadata doesn't support the configuration; the message lists every problem."""


class Reader(Protocol):
    def read(self, view: str, schemas: Iterable[str] = ()) -> list[dict]: ...

    def close(self) -> None: ...


class CsvReader:
    """Reads exports of the views: `<dir>/<view>.csv`, with the views' own column names."""

    def __init__(self, directory: Path):
        self.directory = directory

    def close(self) -> None:
        pass

    def read(self, view: str, schemas: Iterable[str] = ()) -> list[dict]:
        path = self.directory / f"{view}.csv"
        if not path.exists():
            raise MetadataError(f"{path} not found (export of {view})")
        with path.open(encoding="utf-8-sig", newline="") as f:
            return list(csv.DictReader(f))


def connection_params(environ: Mapping[str, str]) -> dict:
    """Snowflake connector settings, from the same variables as the dbt profile."""
    params = {
        "account": environ["SNOWFLAKE_ACCOUNT"],
        "user": environ["SNOWFLAKE_USER"],
        "role": environ.get("SNOWFLAKE_ROLE"),
        "warehouse": environ.get("SNOWFLAKE_WAREHOUSE"),
        "authenticator": environ.get("SNOWFLAKE_AUTHENTICATOR", "externalbrowser"),
        # Refresh runs only queries that finish before it disconnects, so always log out
        # (the connector warns when this isn't set).
        "enable_server_session_keep_alive_auto_detection": False,
    }
    if environ.get("SNOWFLAKE_PRIVATE_KEY_PATH"):
        params["private_key_file"] = environ["SNOWFLAKE_PRIVATE_KEY_PATH"]
        params["private_key_password"] = environ.get("SNOWFLAKE_PRIVATE_KEY_PASSPHRASE")
        params.pop("authenticator")
    return {k: v for k, v in params.items() if v is not None and v != ""}


class SnowflakeReader:  # pragma: no cover - needs a Snowflake account
    """Reads the views from the share, with the same settings as the dbt profile."""

    def __init__(self, database: str):
        import snowflake.connector

        self.database = database
        self.connection = snowflake.connector.connect(**connection_params(os.environ))

    def close(self) -> None:
        self.connection.close()

    def read(self, view: str, schemas: Iterable[str] = ()) -> list[dict]:
        from snowflake.connector import DictCursor

        cursor = self.connection.cursor(DictCursor)
        if view == COLUMNS_VIEW:
            wanted = sorted(set(schemas))
            marks = ", ".join(["%s"] * len(wanted))
            cursor.execute(
                "select TABLE_SCHEMA, TABLE_NAME, COLUMN_NAME, ORDINAL_POSITION, DATA_TYPE "
                f"from {self.database}.INFORMATION_SCHEMA.COLUMNS "
                f"where TABLE_SCHEMA in ({marks})",
                wanted,
            )
        else:
            cursor.execute(f'select * from {self.database}."Release_Details"."{view}"')
        return cursor.fetchall()


def _is_true(value) -> bool:
    return str(value).strip().upper() in {"TRUE", "1", "YES"}


def _get(row: dict, *names: str) -> str:
    """A view's column, whatever its case (`TABLE_SCHEMA` or `Table_Schema`)."""
    lowered = {k.lower(): v for k, v in row.items()}
    for name in names:
        value = lowered.get(name.lower())
        if value is not None:
            return str(value).strip()
    return ""


def _index(rows: list[dict], schema_col: str, table_col: str) -> dict[tuple[str, str], list]:
    index: dict[tuple[str, str], list] = {}
    for row in rows:
        key = (_get(row, schema_col).lower(), _get(row, table_col).lower())
        index.setdefault(key, []).append(row)
    return index


Progress = Callable[[str], None]


def _silent(message: str) -> None:
    pass


def timed(progress: Progress, label: str, action: Callable):
    """Run `action`, reporting `label` before it starts and how long it took after."""
    progress(f"{label} ...")
    started = time.monotonic()
    result = action()
    count = f"{len(result):,} rows, " if isinstance(result, list) else ""
    progress(f"{label}: done ({count}{time.monotonic() - started:.1f}s)")
    return result


def _read(reader: Reader, progress: Progress, view: str, schemas: Iterable[str] = ()) -> list:
    label = (
        f"reading INFORMATION_SCHEMA.COLUMNS for {len(set(schemas))} schema(s)"
        if view == COLUMNS_VIEW
        else f"reading Release_Details.{view}"
    )
    return timed(progress, label, lambda: reader.read(view, schemas))


def build_snapshot(config: Config, reader: Reader, progress: Progress = _silent) -> dict:
    def read(view: str) -> list[dict]:
        return _read(reader, progress, view)

    available = _index(read("All_Available_Tables"), "Table_Schema", "Table_Name")
    keys = _index(read("SCD_Business_Key_Columns"), "TABLE_SCHEMA", "TABLE_NAME")
    computed = _index(read("ComputedColumnDefinitions"), "Schema_Name", "Table_Name")
    renames = read("Data_Dictionary_Table_Name_Changes")
    # Discontinued_Tables names some tables with their `_SCD` suffix and some without.
    discontinued = {
        (_get(r, "Table_Schema").lower(), _get(r, "Table_Name").lower().removesuffix("_scd")): r
        for r in read("Discontinued_Tables")
    }

    problems: list[str] = []
    resolved: dict[str, tuple[TableConfig, dict]] = {}
    for table in config.tables:
        rows = [
            r
            for r in available.get(table.lookup_key, [])
            if _get(r, "Source_DB").lower() == table.source_db.lower()
        ]
        if not rows:
            problems.append(f"{table.ref}: not in All_Available_Tables for {table.source_db}")
            continue
        resolved[table.ref] = (table, rows[0])

    schemas = {
        _get(row, "Underlying_Table_Schema") or table.schema for table, row in resolved.values()
    }
    columns = _index(_read(reader, progress, COLUMNS_VIEW, schemas), "TABLE_SCHEMA", "TABLE_NAME")
    progress(f"checking {len(config.tables)} configured table(s)")

    tables: dict[str, dict] = {}
    for ref, (table, row) in resolved.items():
        schema = _get(row, "Underlying_Table_Schema") or table.schema
        base = _get(row, "Underlying_Table_Name") or table.table
        object_name = f"{config.table_prefix}{base}"
        found = columns.get((schema.lower(), object_name.lower()))
        if not found:
            problems.append(f"{ref}: no columns found for {schema}.{object_name}")
            continue
        key_rows = keys.get(table.lookup_key, [])
        key = [
            strip_brackets(_get(key_rows[0], col))
            for col in ("Business_Key_Column_1", "Business_Key_Column_2")
            if key_rows and _get(key_rows[0], col)
        ]
        if table.business_key:
            # Configured only where UKHFD lists no key; UKHFD's own key always wins.
            if key and key != list(table.business_key):
                problems.append(
                    f"{ref}: `business_key` is {list(table.business_key)} but UKHFD's key is "
                    f"{key}; remove the setting"
                )
                continue
            key = list(table.business_key)
        elif not key_rows and table.model:
            # A source-only table (`model: false`) needs no key: most ODS_API objects aren't SCD.
            problems.append(
                f"{ref}: no row in SCD_Business_Key_Columns; set `business_key` in its entry "
                "if UKHFD has none"
            )
            continue
        found.sort(key=lambda r: int(_get(r, "ORDINAL_POSITION") or 0))
        key_parts = {}
        for computed_row in computed.get(table.lookup_key, []):
            used = [c for c in _get(computed_row, "All_Columns_Used").split("|") if c]
            key_parts[_get(computed_row, "Column_Name")] = used
        schema_key, table_key = table.lookup_key
        stopped = discontinued.get((schema_key, table_key.removesuffix("_scd")), {})
        tables[ref] = {
            "source_db": table.source_db,
            "schema": _get(found[0], "TABLE_SCHEMA"),
            "object": _get(found[0], "TABLE_NAME"),
            "description": _get(row, "Table_Description"),
            "source_notes": _get(row, "Source_Notes"),
            "licence": _get(row, "Licence"),
            "licence_notes": _get(row, "Licence_Notes"),
            "is_licence_even_more_care_required": _is_true(
                _get(row, "Licence_Even_More_Care_Reqd")
            ),
            "is_discontinued": _is_true(_get(row, "Discontinued")),
            "discontinued_on": _get(stopped, "Discontinued_Date")[:10],
            "discontinued_notes": " ".join(_get(stopped, "Notes").split()),
            "business_key": key,
            "computed_columns": key_parts,
            "columns": [
                {"name": _get(c, "COLUMN_NAME"), "type": _get(c, "DATA_TYPE")} for c in found
            ],
        }

    if problems:
        raise MetadataError("\n".join(problems))

    return {
        "refreshed_on": dt.date.today().isoformat(),
        "tables": dict(sorted(tables.items())),
        "renames": sorted(
            (
                {
                    "schema": _get(r, "Schema_Name"),
                    "original": _get(r, "Original_Table_Name"),
                    "new": _get(r, "New_Table_Name"),
                    "change_request": _get(r, "CRCode"),
                    "effective_from": _get(r, "Effective_From"),
                }
                for r in renames
            ),
            key=lambda r: (r["schema"].lower(), r["original"].lower(), r["effective_from"]),
        ),
    }


def write_snapshot(path: Path, snapshot: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        json.dumps(snapshot, indent=2, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n"
    )


def read_snapshot(path: Path) -> dict:
    if not path.exists():
        return {"tables": {}, "renames": []}
    return json.loads(path.read_text(encoding="utf-8"))
