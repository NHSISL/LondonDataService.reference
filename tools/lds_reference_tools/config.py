"""Reading `config/ukhd.yml`: which UKHFD tables to present, and how."""

from __future__ import annotations

import string
from dataclasses import dataclass, field
from pathlib import Path

import yaml

CONFIG_PATH = Path("config") / "ukhd.yml"
DESCRIPTIONS_PATH = Path("config") / "column_descriptions.yml"
METADATA_PATH = Path("metadata") / "ukhd.json"
MODELS_PATH = Path("models") / "ukhd"


class ConfigError(Exception):
    """The configuration can't be used; the message says what to change."""


@dataclass(frozen=True)
class TableConfig:
    schema: str
    table: str
    source_db: str = "UKHD"
    history: bool = False
    is_kept_on_discontinue: bool = False
    model: bool = True  # false: declare the source only, for hand-written models
    business_key: tuple[str, ...] = ()  # only where SCD_Business_Key_Columns has no row

    @property
    def ref(self) -> str:
        return f"{self.schema}.{self.table}"

    @property
    def lookup_key(self) -> tuple[str, str]:
        return (self.schema.lower(), self.table.lower())


@dataclass(frozen=True)
class ScdColumns:
    is_latest: str
    effective_from: str
    effective_to: str
    in_source: tuple[str, ...]
    dropped: tuple[str, ...]

    def all(self) -> set[str]:
        names = {self.is_latest, self.effective_from, self.effective_to, *self.in_source}
        return {n.lower() for n in names | set(self.dropped)}


@dataclass(frozen=True)
class SchemaLayout:
    """How the tables of one UKHFD schema are presented, where they share one shape."""

    column_renames: dict[str, str] = field(default_factory=dict)  # lower-case source -> output
    drop_columns: tuple[str, ...] = ()  # source names, never presented
    drop_empty_columns: tuple[str, ...] = ()  # never presented; the source is tested empty
    business_key: tuple[str, ...] = ()  # replaces UKHFD's key; one of its parts
    is_blank_text_null: bool = False  # blank text in the columns kept (but the key) -> null
    column_order: tuple[str, ...] = ()  # output names first, in this order; the rest after

    def drops(self, column: str) -> bool:
        lowered = column.lower()
        return any(c.lower() == lowered for c in (*self.drop_columns, *self.drop_empty_columns))


@dataclass(frozen=True)
class Config:
    table_prefix: str
    scd: ScdColumns
    drop_column_prefixes: tuple[str, ...]
    column_renames: dict[str, str]
    schema_aliases: dict[str, str]
    tables: tuple[TableConfig, ...]
    descriptions: dict[str, str] = field(default_factory=dict)
    # The schema a model's table is built in; `{schema}` is the model's folder.
    output_schema: str = "ukhd__{schema}"
    schema_layouts: dict[str, SchemaLayout] = field(default_factory=dict)  # lower-case schema

    def layout(self, schema: str) -> SchemaLayout:
        return self.schema_layouts.get(schema.lower()) or SchemaLayout()


def _require(mapping: dict, key: str, where: str):
    if key not in mapping:
        raise ConfigError(f"{where}: `{key}` is required")
    return mapping[key]


def _business_key(entry: dict, where: str) -> tuple[str, ...]:
    if "business_key" not in entry:
        return ()
    key = entry["business_key"]
    if not isinstance(key, list) or not 1 <= len(key) <= 2:
        raise ConfigError(f"{where}: `business_key` must list one or two columns")
    return tuple(str(k) for k in key)


def _names(value, key: str, where: str) -> tuple[str, ...]:
    if value is None:
        return ()
    if not isinstance(value, list):
        raise ConfigError(f"{where}: `{key}` must be a list of column names")
    return tuple(str(v) for v in value)


def _schema_layout(raw: dict, where: str) -> SchemaLayout:
    if not isinstance(raw, dict):
        raise ConfigError(f"{where}: must be a mapping of settings")
    unknown = set(raw) - {
        "column_renames",
        "drop_columns",
        "drop_empty_columns",
        "business_key",
        "is_blank_text_null",
        "column_order",
    }
    if unknown:
        raise ConfigError(f"{where}: unknown setting(s) {sorted(unknown)}")
    renames = {str(k).lower(): str(v) for k, v in (raw.get("column_renames") or {}).items()}
    drop = _names(raw.get("drop_columns"), "drop_columns", where)
    drop_empty = _names(raw.get("drop_empty_columns"), "drop_empty_columns", where)
    key = _business_key(raw, where)
    order = _names(raw.get("column_order"), "column_order", where)
    for name in order:
        if order.count(name) > 1:
            raise ConfigError(f"{where}: `column_order` names `{name}` twice")
    if not isinstance(raw.get("is_blank_text_null", False), bool):
        raise ConfigError(f"{where}: `is_blank_text_null` must be true or false")
    both = {c.lower() for c in drop} & {c.lower() for c in drop_empty}
    for column in (*drop, *drop_empty):
        lowered = column.lower()
        if lowered in both:
            raise ConfigError(
                f"{where}: `{column}` is in both `drop_columns` and `drop_empty_columns`"
            )
        if lowered in {k.lower() for k in key}:
            raise ConfigError(f"{where}: `{column}` is the business key, so it can't be dropped")
        if lowered in renames:
            raise ConfigError(f"{where}: `{column}` is both renamed and dropped")
    return SchemaLayout(
        column_renames=renames,
        drop_columns=drop,
        drop_empty_columns=drop_empty,
        business_key=key,
        is_blank_text_null=raw.get("is_blank_text_null", False),
        column_order=order,
    )


def load_config(project_dir: Path) -> Config:
    path = project_dir / CONFIG_PATH
    if not path.exists():
        raise ConfigError(f"{path} not found")
    raw = yaml.safe_load(path.read_text(encoding="utf-8")) or {}
    where = str(CONFIG_PATH)

    scd_raw = _require(raw, "scd_columns", where)
    scd = ScdColumns(
        is_latest=_require(scd_raw, "is_latest", f"{where} scd_columns"),
        effective_from=_require(scd_raw, "effective_from", f"{where} scd_columns"),
        effective_to=_require(scd_raw, "effective_to", f"{where} scd_columns"),
        in_source=tuple(scd_raw.get("in_source") or ()),
        dropped=tuple(scd_raw.get("dropped") or ()),
    )

    tables = []
    seen: set[tuple[str, str]] = set()
    for i, entry in enumerate(raw.get("tables") or []):
        at = f"{where} tables[{i}]"
        unknown = set(entry) - {
            "schema",
            "table",
            "source_db",
            "history",
            "is_kept_on_discontinue",
            "model",
            "business_key",
        }
        if unknown:
            raise ConfigError(f"{at}: unknown setting(s) {sorted(unknown)}")
        table = TableConfig(
            schema=_require(entry, "schema", at),
            table=_require(entry, "table", at),
            source_db=entry.get("source_db", "UKHD"),
            history=bool(entry.get("history", False)),
            is_kept_on_discontinue=bool(entry.get("is_kept_on_discontinue", False)),
            model=bool(entry.get("model", True)),
            business_key=_business_key(entry, at),
        )
        if table.history and not table.model:
            raise ConfigError(f"{at}: `history: true` needs a model; remove `model: false`")
        if table.lookup_key in seen:
            raise ConfigError(f"{at}: {table.ref} is listed twice")
        seen.add(table.lookup_key)
        tables.append(table)

    renames = {str(k).lower(): str(v) for k, v in (raw.get("column_renames") or {}).items()}
    layouts = {
        str(schema).lower(): _schema_layout(layout or {}, f"{where} schema_layouts.{schema}")
        for schema, layout in (raw.get("schema_layouts") or {}).items()
    }
    output_schema = _output_schema(path.name, str(raw.get("output_schema", "ukhd__{schema}")))
    descriptions_path = project_dir / DESCRIPTIONS_PATH
    descriptions = {}
    if descriptions_path.exists():
        loaded = yaml.safe_load(descriptions_path.read_text(encoding="utf-8")) or {}
        descriptions = {str(k).lower(): str(v).strip() for k, v in loaded.items()}

    return Config(
        table_prefix=raw.get("table_prefix", ""),
        scd=scd,
        drop_column_prefixes=tuple(p.lower() for p in raw.get("drop_column_prefixes") or ()),
        column_renames=renames,
        schema_aliases={str(k): str(v) for k, v in (raw.get("schema_aliases") or {}).items()},
        tables=tuple(tables),
        descriptions=descriptions,
        output_schema=output_schema,
        schema_layouts=layouts,
    )


def _output_schema(file: str, template: str) -> str:
    """`output_schema`, checked: it names each UKHD schema's own schema, with `{schema}` once.

    One schema for every UKHD schema would put tables of the same name together, so `{schema}`
    must be there; escaped braces (`{{schema}}`) are literal text, and any other field would fail
    when models are generated.
    """
    try:
        parts = list(string.Formatter().parse(template))
    except ValueError as error:
        raise ConfigError(f"{file}: `output_schema` is not a template ({error})") from None
    fields = [(name, spec, conversion) for _, name, spec, conversion in parts if name is not None]
    for name, spec, conversion in fields:
        if name != "schema" or spec or conversion:
            shown = (
                "{"
                + name
                + (f"!{conversion}" if conversion else "")
                + (f":{spec}" if spec else "")
                + "}"
            )
            raise ConfigError(f"{file}: `output_schema` can only use `{{schema}}`, not `{shown}`")
    if len(fields) != 1:
        raise ConfigError(f"{file}: `output_schema` must contain `{{schema}}` once")
    return template
