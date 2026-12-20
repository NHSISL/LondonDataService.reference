"""`lds-reference refresh`, `generate`, `docs-catalog` and `docs-types`."""

from __future__ import annotations

import argparse
import json
import os
import sys
from pathlib import Path

from . import generate as gen
from .config import METADATA_PATH, ConfigError, load_config
from .docs_catalog import add_types_to_yaml, catalog_from_test_build
from .metadata import (
    CsvReader,
    MetadataError,
    SnowflakeReader,
    build_snapshot,
    read_snapshot,
    timed,
    write_snapshot,
)


def _progress(message: str) -> None:
    print(message, file=sys.stderr, flush=True)


def _connect(database: str):  # pragma: no cover - needs a Snowflake account
    user = os.environ.get("SNOWFLAKE_USER", "?")
    label = f"connecting to Snowflake as {user}"
    if os.environ.get("SNOWFLAKE_AUTHENTICATOR", "externalbrowser") == "externalbrowser":
        label += " (sign in in the browser window that opens)"
    return timed(_progress, label, lambda: SnowflakeReader(database))


def _refresh(args) -> int:
    config = load_config(args.project_dir)
    # Reading from Snowflake needs an account, so tests use CSV exports.
    reader = CsvReader(args.from_csv) if args.from_csv else _connect(args.database)
    try:
        snapshot = build_snapshot(config, reader, _progress)
    finally:
        reader.close()
    write_snapshot(args.project_dir / METADATA_PATH, snapshot)
    print(f"wrote {METADATA_PATH.as_posix()}: {len(snapshot['tables'])} table(s)")
    return 0


def _generate(args) -> int:
    config = load_config(args.project_dir)
    snapshot = read_snapshot(args.project_dir / METADATA_PATH)
    result = gen.generate(config, snapshot, args.project_dir)
    for warning in result.warnings:
        print(f"warning: {warning}", file=sys.stderr)
    if result.errors:
        for error in result.errors:
            print(f"error: {error}", file=sys.stderr)
        return 1
    changes = gen.differences(result, args.project_dir)
    if args.check:
        if changes:
            print("generated files are out of date; run `lds-reference generate`:")
            print("\n".join(f"  {c}" for c in changes))
            return 1
        print("generated files are up to date")
        return 0
    gen.write(result, args.project_dir)
    print("\n".join(changes) if changes else "no changes")
    return 0


def _docs_catalog(args) -> int:
    test_catalog = json.loads(args.test_catalog.read_text(encoding="utf-8"))
    manifest = json.loads(args.manifest.read_text(encoding="utf-8"))
    catalog = catalog_from_test_build(test_catalog, manifest)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(catalog), encoding="utf-8")
    print(f"wrote {args.output}: column types for {len(catalog['nodes'])} model(s) and seed(s)")
    return 0


def _docs_types(args) -> int:
    test_catalog = json.loads(args.test_catalog.read_text(encoding="utf-8"))
    changed = add_types_to_yaml(args.project_dir, test_catalog)
    print(f"added column types to {len(changed)} YAML file(s)")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="lds-reference")
    parser.add_argument("--project-dir", type=Path, default=Path("."))
    commands = parser.add_subparsers(dest="command", required=True)

    refresh = commands.add_parser(
        "refresh", help=f"rewrite {METADATA_PATH.as_posix()} from the share"
    )
    refresh.add_argument("--database", default="UKHFD", help="the share's database")
    refresh.add_argument(
        "--from-csv", type=Path, help="read CSV exports of the views from this folder instead"
    )
    refresh.set_defaults(run=_refresh)

    generate = commands.add_parser("generate", help="write the models from the snapshot")
    generate.add_argument(
        "--check", action="store_true", help="change nothing; fail if files are out of date"
    )
    generate.set_defaults(run=_generate)

    docs_catalog = commands.add_parser(
        "docs-catalog",
        help="column types for the docs site, from the integration tests' DuckDB catalog",
    )
    docs_catalog.add_argument("--test-catalog", type=Path, required=True)
    docs_catalog.add_argument("--manifest", type=Path, required=True)
    docs_catalog.add_argument("--output", type=Path, required=True)
    docs_catalog.set_defaults(run=_docs_catalog)

    docs_types = commands.add_parser(
        "docs-types",
        help="add the integration tests' DuckDB column types to the YAML (docs builds only)",
    )
    docs_types.add_argument("--test-catalog", type=Path, required=True)
    docs_types.set_defaults(run=_docs_types)

    args = parser.parse_args(argv)
    try:
        return args.run(args)
    except (ConfigError, MetadataError) as error:
        print(f"error: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
