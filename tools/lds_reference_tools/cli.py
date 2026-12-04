"""`lds-reference refresh` and `lds-reference generate`."""

from __future__ import annotations

import argparse
import os
import sys
from pathlib import Path

from . import generate as gen
from .config import METADATA_PATH, ConfigError, load_config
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

    args = parser.parse_args(argv)
    try:
        return args.run(args)
    except (ConfigError, MetadataError) as error:
        print(f"error: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
