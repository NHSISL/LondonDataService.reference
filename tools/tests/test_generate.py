import json
import shutil
from pathlib import Path

import pytest
import yaml
from conftest import INTEGRATION, REPO, edit_csv
from lds_reference_tools.cli import main


def refresh(project: Path) -> int:
    return main(["--project-dir", str(project), "refresh", "--from-csv", str(project / "views")])


def generate(project: Path, *extra: str) -> int:
    return main(["--project-dir", str(project), "generate", *extra])


def snapshot(project: Path) -> dict:
    return json.loads((project / "metadata" / "ukhd.json").read_text(encoding="utf-8"))


def set_config(project: Path, change) -> None:
    path = project / "config" / "ukhd.yml"
    data = yaml.safe_load(path.read_text(encoding="utf-8"))
    change(data)
    path.write_text(yaml.safe_dump(data, sort_keys=False), encoding="utf-8")


# --- the committed projects -----------------------------------------------------------------


@pytest.mark.parametrize("project_dir", [REPO, INTEGRATION], ids=["root", "integration_tests"])
def test_committed_generated_files_are_current(project_dir, capsys):
    assert generate(project_dir, "--check") == 0, capsys.readouterr().out


def test_integration_config_matches_root_config_apart_from_tables():
    def settings(path: Path) -> dict:
        data = yaml.safe_load(path.read_text(encoding="utf-8"))
        data.pop("tables")
        return data

    assert settings(INTEGRATION / "config" / "ukhd.yml") == settings(REPO / "config" / "ukhd.yml")
    assert (INTEGRATION / "config" / "column_descriptions.yml").read_text(encoding="utf-8") == (
        REPO / "config" / "column_descriptions.yml"
    ).read_text(encoding="utf-8")


def test_committed_snapshot_of_integration_tests_matches_its_views(tmp_path):
    for folder in ("config", "synthetic_views"):
        shutil.copytree(INTEGRATION / folder, tmp_path / folder)
    main(
        ["--project-dir", str(tmp_path), "refresh", "--from-csv", str(tmp_path / "synthetic_views")]
    )
    fresh, committed = (
        snapshot(tmp_path),
        json.loads((INTEGRATION / "metadata" / "ukhd.json").read_text(encoding="utf-8")),
    )
    fresh.pop("refreshed_on"), committed.pop("refreshed_on")
    assert fresh == committed


# --- refresh --------------------------------------------------------------------------------


def test_refresh_resolves_object_columns_key_and_licence(project):
    assert refresh(project) == 0
    shade = snapshot(project)["tables"]["Example_Lookups.Lookup_Shade_SCD"]
    assert shade["object"] == "dim_Lookup_Shade_SCD"
    assert shade["business_key"] == ["Unique_Column"]
    assert shade["computed_columns"] == {"Unique_Column": ["CD"]}
    assert [c["name"] for c in shade["columns"]][:3] == ["CD", "DESC", "Unique_Column"]
    pair = snapshot(project)["tables"]["Example_Lookups.Service_Pair_SCD"]
    assert pair["business_key"] == ["Department_Code", "Service_Code"]
    assert pair["is_licence_even_more_care_required"] is True


def test_refresh_matches_names_in_any_case(project):
    set_config(project, lambda d: d["tables"][1].update(table="LOOKUP_shade_scd"))
    assert refresh(project) == 0
    assert snapshot(project)["tables"]["Example_Lookups.LOOKUP_shade_scd"]["object"] == (
        "dim_Lookup_Shade_SCD"
    )


def test_refresh_reports_every_problem_and_writes_nothing(project, capsys):
    set_config(
        project,
        lambda d: d["tables"].extend(
            [
                {"schema": "Example_Lookups", "table": "Missing_SCD"},
                {"schema": "Example_Lookups", "table": "Retired_Thing_SCD"},
            ]
        ),
    )
    edit_csv(project / "views" / "SCD_Business_Key_Columns.csv", "Lookup_Shade_SCD", "Other_SCD")
    assert refresh(project) == 1
    err = capsys.readouterr().err
    assert "Example_Lookups.Missing_SCD: not in All_Available_Tables for UKHD" in err
    assert "Example_Lookups.Retired_Thing_SCD: no columns found" in err
    assert "Example_Lookups.Lookup_Shade_SCD: no row in SCD_Business_Key_Columns" in err
    assert not (project / "metadata").exists()


def test_refresh_needs_every_export(project, capsys):
    (project / "views" / "COLUMNS.csv").unlink()
    assert refresh(project) == 1
    assert "COLUMNS.csv not found" in capsys.readouterr().err


def test_refresh_follows_the_underlying_table(project):
    edit_csv(
        project / "views" / "All_Available_Tables.csv",
        "INFORMATION_SCHEMA_UKHD,Example_Lookups,Lookup_Shade_SCD,",
        "INFORMATION_SCHEMA_UKHD,Example_Lookups,Shade_Lookup_SCD,",
    )
    edit_csv(project / "views" / "COLUMNS.csv", "dim_Lookup_Shade_SCD", "dim_Shade_Lookup_SCD")
    assert refresh(project) == 0
    assert snapshot(project)["tables"][SHADE]["object"] == "dim_Shade_Lookup_SCD"


def test_refresh_uses_the_table_itself_without_an_underlying_table(project):
    edit_csv(
        project / "views" / "All_Available_Tables.csv",
        "INFORMATION_SCHEMA_UKHD,Example_Lookups,Lookup_Shade_SCD,",
        ",,,",
    )
    assert refresh(project) == 0
    assert snapshot(project)["tables"][SHADE]["object"] == "dim_Lookup_Shade_SCD"


# --- generate -------------------------------------------------------------------------------


def test_generate_writes_models_and_check_then_passes(project, capsys):
    refresh(project)
    assert generate(project, "--check") == 1
    assert "new: models/ukhd/example_lookups/example_lookups__lookup_shade.sql" in (
        capsys.readouterr().out
    )
    assert generate(project) == 0
    assert generate(project, "--check") == 0
    assert generate(project) == 0
    assert "no changes" in capsys.readouterr().out


def test_generate_removes_models_no_longer_configured(project, capsys):
    refresh(project)
    generate(project)
    history = project / "models/ukhd/example_lookups/example_lookups__service_pair__history.sql"
    assert history.exists()
    set_config(project, lambda d: d["tables"][2].pop("history"))
    assert generate(project, "--check") == 1
    assert "removed: models/ukhd/example_lookups/example_lookups__service_pair__history.sql" in (
        capsys.readouterr().out
    )
    generate(project)
    assert not history.exists()
    set_config(project, lambda d: d.update(tables=[]))
    generate(project)
    assert not (project / "models" / "ukhd" / "example_lookups").exists()


def test_generate_keeps_files_it_did_not_write(project):
    refresh(project)
    generate(project)
    own = project / "models/ukhd/example_lookups/custom.sql"
    own.write_text("select 1\n", encoding="utf-8")
    set_config(project, lambda d: d.update(tables=[]))
    generate(project)
    assert own.exists()


def test_model_yml_documents_columns_tests_and_licence(project):
    refresh(project)
    generate(project)
    shade = yaml.safe_load(
        (project / "models/ukhd/example_lookups/example_lookups__lookup_shade.yml").read_text(
            encoding="utf-8"
        )
    )["models"][0]
    columns = {c["name"]: c for c in shade["columns"]}
    assert list(columns)[-2:] == ["is_in_source", "effective_from"]
    assert "Not yet described" in columns["cd"]["description"]
    assert columns["cd"]["config"] == {"meta": {"source_column": "CD"}}
    assert shade["config"]["meta"]["business_key_built_from"] == {"unique_column": ["CD"]}
    assert shade["data_tests"] == [
        {"lds_reference.unique_key": {"arguments": {"columns": ["unique_column"]}}}
    ]
    folder = project / "models/ukhd/data_dictionary"
    current = yaml.safe_load(
        (folder / "data_dictionary__example_ward_type.yml").read_text(encoding="utf-8")
    )
    columns = {c["name"]: c for c in current["models"][0]["columns"]}
    assert columns["valid_from"]["description"] == '{{ doc("valid_from") }}'
    history = yaml.safe_load(
        (folder / "data_dictionary__example_ward_type__history.yml").read_text(encoding="utf-8")
    )
    names = [c["name"] for c in history["models"][0]["columns"]]
    assert names[-4:] == ["is_in_source", "effective_from", "effective_to", "is_latest"]


def test_models_build_in_a_schema_per_ukhd_schema_named_without_its_prefix(project):
    # `data_dictionary__example_ward_type` is the table `ukhd__data_dictionary.example_ward_type`:
    # the model name keeps the prefix (refs stay unique), the table doesn't repeat its schema.
    refresh(project)
    generate(project)
    folder = project / "models/ukhd/data_dictionary"
    for file, alias in [
        ("data_dictionary__example_ward_type.yml", "example_ward_type"),
        ("data_dictionary__example_ward_type__history.yml", "example_ward_type__history"),
    ]:
        config = yaml.safe_load((folder / file).read_text(encoding="utf-8"))["models"][0]["config"]
        assert (config["schema"], config["alias"]) == ("ukhd__data_dictionary", alias)


def test_output_schema_is_configurable(project):
    set_config(project, lambda d: d.update(output_schema="ref_{schema}"))
    refresh(project)
    generate(project)
    file = project / "models/ukhd/data_dictionary/data_dictionary__example_ward_type.yml"
    config = yaml.safe_load(file.read_text(encoding="utf-8"))["models"][0]["config"]
    assert config["schema"] == "ref_data_dictionary"


def test_sql_passes_source_names_and_drops_scd_and_fivetran_columns(project):
    refresh(project)
    generate(project)
    sql = (project / "models/ukhd/example_lookups/example_lookups__lookup_shade.sql").read_text(
        encoding="utf-8"
    )
    assert "source('ukhd__example_lookups', 'dim_Lookup_Shade_SCD')" in sql
    assert "['DESC', 'description']" in sql
    assert "in_source='In_Source_Data'" in sql
    for dropped in ("_FIVETRAN_SYNCED", "Import_Date", "Created_Date", "'Effective_To'"):
        assert dropped not in sql
    pair = (project / "models/ukhd/example_lookups/example_lookups__service_pair.sql").read_text(
        encoding="utf-8"
    )
    assert "in_source=none" in pair


def test_tables_not_yet_refreshed_are_a_warning(project, capsys):
    refresh(project)
    set_config(project, lambda d: d["tables"].append({"schema": "Other", "table": "New_SCD"}))
    assert generate(project) == 0
    assert "Other.New_SCD: not in metadata/ukhd.json yet" in capsys.readouterr().err


def _break(project: Path, ref: str, change) -> None:
    path = project / "metadata" / "ukhd.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    change(data["tables"][ref], data)
    path.write_text(json.dumps(data), encoding="utf-8")


SHADE = "Example_Lookups.Lookup_Shade_SCD"


@pytest.mark.parametrize(
    ("change", "message"),
    [
        (lambda t, d: t.update(is_discontinued=True), "marks this table discontinued"),
        (
            lambda t, d: d["renames"].append(
                {
                    "schema": "Example_Lookups",
                    "original": "Lookup_Shade",
                    "new": "Shade_Lookup",
                    "change_request": "CR9",
                    "effective_from": "2026-01-01",
                }
            ),
            "renamed to Shade_Lookup (CR9, effective 2026-01-01)",
        ),
        (
            lambda t, d: t["columns"].append({"name": "Order", "type": "TEXT"}),
            "would be named `order`, a reserved word",
        ),
        (
            lambda t, d: t["columns"].append({"name": "cd", "type": "TEXT"}),
            "columns `CD` and `cd` are both named `cd`",
        ),
        (
            lambda t, d: t["columns"].append({"name": "Is_Latest_", "type": "TEXT"}),
            "clashes with the added `is_latest`",
        ),
        (
            lambda t, d: t.update(business_key=["Missing"]),
            "business key column `Missing` is not among its columns",
        ),
        (lambda t, d: t.update(business_key=[]), "has no business key"),
        (
            lambda t, d: t.update(columns=[c for c in t["columns"] if c["name"] != "Is_Latest"]),
            "has no `Is_Latest` column",
        ),
    ],
)
def test_generate_refuses_what_it_cannot_present(project, capsys, change, message):
    refresh(project)
    _break(project, SHADE, change)
    assert generate(project) == 1
    assert message in capsys.readouterr().err
    assert not (project / "models").exists()


def test_two_tables_making_one_model_is_an_error(project, capsys):
    refresh(project)
    set_config(project, lambda d: d.update(schema_aliases={"Data_Dictionary": "example_lookups"}))
    set_config(project, lambda d: d.pop("schema_layouts"))  # Lookup_Shade isn't a code list
    set_config(
        project,
        lambda d: d["tables"].append({"schema": "Data_Dictionary", "table": "Lookup_Shade_SCD"}),
    )
    _break(
        project,
        SHADE,
        lambda t, d: d["tables"].update({"Data_Dictionary.Lookup_Shade_SCD": dict(t)}),
    )
    assert generate(project) == 1
    assert "both make model example_lookups__lookup_shade" in capsys.readouterr().err


def test_check_reports_a_changed_file(project, capsys):
    refresh(project)
    generate(project)
    sql = project / "models/ukhd/example_lookups/example_lookups__lookup_shade.sql"
    sql.write_text(sql.read_text(encoding="utf-8") + "-- edited\n", encoding="utf-8")
    assert generate(project, "--check") == 1
    assert "changed: models/ukhd/example_lookups/example_lookups__lookup_shade.sql" in (
        capsys.readouterr().out
    )


def test_generate_without_a_snapshot_warns_for_every_table(project, capsys):
    assert generate(project) == 0
    configured = yaml.safe_load((project / "config/ukhd.yml").read_text("utf-8"))["tables"]
    assert capsys.readouterr().err.count("not in metadata/ukhd.json yet") == len(configured)


# --- config ---------------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("change", "message"),
    [
        (lambda d: d.pop("scd_columns"), "`scd_columns` is required"),
        (lambda d: d["scd_columns"].pop("is_latest"), "`is_latest` is required"),
        (lambda d: d["tables"].append({"schema": "X"}), "`table` is required"),
        (
            lambda d: d["tables"].append({"schema": "X", "table": "Y", "histroy": True}),
            "unknown setting(s) ['histroy']",
        ),
        (lambda d: d["tables"].append(dict(d["tables"][0])), "is listed twice"),
        (lambda d: d.update(output_schema="ukhd"), "`output_schema` must contain `{schema}`"),
        # Escaped braces are literal text: every folder would get the schema `ukhd__{schema}`.
        (lambda d: d.update(output_schema="ukhd__{{schema}}"), "must contain `{schema}`"),
        (
            lambda d: d.update(output_schema="ref_{database}_{schema}"),
            "`output_schema` can only use `{schema}`, not `{database}`",
        ),
        (lambda d: d.update(output_schema="ukhd__{schema!r}"), "can only use `{schema}`"),
        (lambda d: d.update(output_schema="ukhd__{schema:>9}"), "can only use `{schema}`"),
        (lambda d: d.update(output_schema="ukhd__{schema"), "`output_schema` is not a template"),
    ],
)
def test_config_errors(project, capsys, change, message):
    set_config(project, change)
    assert generate(project) == 1
    assert message in capsys.readouterr().err


def test_missing_config(tmp_path, capsys):
    assert generate(tmp_path) == 1
    assert "ukhd.yml not found" in capsys.readouterr().err


# --- discontinued tables --------------------------------------------------------------------


def _discontinue_shade(project: Path, name: str = "Lookup_Shade") -> None:
    edit_csv(
        project / "views" / "All_Available_Tables.csv",
        "curly quotes.,https://example.org/shade,Example Public Licence,Synthetic,FALSE",
        "curly quotes.,https://example.org/shade,Example Public Licence,Synthetic,TRUE",
    )
    with (project / "views" / "Discontinued_Tables.csv").open(
        "a", encoding="utf-8", newline=""
    ) as f:
        f.write(
            '2026-02-17 00:00:00.000,"No longer supplied.\r\n Use another.",'
            f"{name},Example_Lookups\n"
        )


@pytest.mark.parametrize("name", ["Lookup_Shade", "Lookup_Shade_SCD"])
def test_refresh_records_when_and_why_a_table_was_discontinued(project, name):
    _discontinue_shade(project, name)
    assert refresh(project) == 0
    shade = snapshot(project)["tables"][SHADE]
    assert shade["is_discontinued"] is True
    assert shade["discontinued_on"] == "2026-02-17"
    assert shade["discontinued_notes"] == "No longer supplied. Use another."
    ward = snapshot(project)["tables"]["Data_Dictionary.Example_Ward_Type_SCD"]
    assert (ward["discontinued_on"], ward["discontinued_notes"]) == ("", "")


def test_a_discontinued_table_is_refused_with_why(project, capsys):
    _discontinue_shade(project)
    refresh(project)
    assert generate(project) == 1
    assert (
        "Example_Lookups.Lookup_Shade_SCD: UKHFD marks this table discontinued on 2026-02-17 "
        "(No longer supplied. Use another.); remove it from the config, or set "
        "`is_kept_on_discontinue: true`"
    ) in capsys.readouterr().err


def test_a_discontinued_table_is_kept_when_asked_and_says_so(project):
    _discontinue_shade(project)
    refresh(project)
    set_config(project, lambda d: d["tables"][1].update(is_kept_on_discontinue=True))
    assert generate(project) == 0
    yml = project / "models/ukhd/example_lookups/example_lookups__lookup_shade.yml"
    model = yaml.safe_load(yml.read_text(encoding="utf-8"))["models"][0]
    assert (
        "**Discontinued by UKHFD on 2026-02-17 (No longer supplied. Use another.).**"
        in (model["description"])
    )
    assert model["config"]["meta"]["is_discontinued"] is True
    assert model["config"]["meta"]["discontinued_on"] == "2026-02-17"


def test_keeping_a_table_that_is_not_discontinued_is_a_warning(project, capsys):
    refresh(project)
    set_config(project, lambda d: d["tables"][1].update(is_kept_on_discontinue=True))
    assert generate(project) == 0
    assert "`is_kept_on_discontinue` is set but UKHFD doesn't mark it discontinued" in (
        capsys.readouterr().err
    )
    model = yaml.safe_load(
        (project / "models/ukhd/example_lookups/example_lookups__lookup_shade.yml").read_text(
            encoding="utf-8"
        )
    )["models"][0]
    assert "is_discontinued" not in model["config"]["meta"]


# --- portability ----------------------------------------------------------------------------


def test_files_are_read_and_written_as_utf8_whatever_the_platform(project):
    """On Windows the default encoding is cp1252: every file access must name UTF-8.

    Runs the CLI with Python's default-encoding warning turned into an error, so a missing
    `encoding=` fails here on any platform. The synthetic description has a curly apostrophe.
    """
    import subprocess
    import sys

    def run(*args: str) -> subprocess.CompletedProcess:
        return subprocess.run(
            [
                sys.executable,
                "-X",
                "warn_default_encoding",
                "-W",
                "error::EncodingWarning",
                "-m",
                "lds_reference_tools.cli",
                "--project-dir",
                str(project),
                *args,
            ],
            capture_output=True,
            text=True,
            encoding="utf-8",
        )

    for args in (
        ("refresh", "--from-csv", str(project / "views")),
        ("generate",),
        ("generate", "--check"),
    ):
        result = run(*args)
        assert result.returncode == 0, result.stderr
    yml = project / "models/ukhd/example_lookups/example_lookups__lookup_shade.yml"
    assert "UKHD’s descriptions" in yml.read_bytes().decode("utf-8")
    assert b"\r\n" not in yml.read_bytes()


def test_changes_are_listed_with_forward_slashes(project, capsys):
    refresh(project)
    generate(project, "--check")
    out = capsys.readouterr().out
    assert "new: models/ukhd/example_lookups/example_lookups__lookup_shade.sql" in out
    assert "\\" not in out


def test_files_written_in_another_encoding_are_rewritten(project, capsys):
    """Files an older version wrote in cp1252 (Windows) are changed, not a crash."""
    refresh(project)
    generate(project)
    yml = project / "models/ukhd/example_lookups/example_lookups__lookup_shade.yml"
    yml.write_bytes(yml.read_text(encoding="utf-8").encode("cp1252"))
    assert generate(project, "--check") == 1
    assert "changed: models/ukhd/example_lookups/example_lookups__lookup_shade.yml" in (
        capsys.readouterr().out
    )
    assert generate(project) == 0
    assert "UKHD’s descriptions" in yml.read_bytes().decode("utf-8")


def test_refresh_reports_each_step_as_it_goes(project, capsys):
    assert refresh(project) == 0
    err = capsys.readouterr().err.splitlines()
    for view in (
        "All_Available_Tables",
        "SCD_Business_Key_Columns",
        "ComputedColumnDefinitions",
        "Data_Dictionary_Table_Name_Changes",
        "Discontinued_Tables",
    ):
        assert f"reading Release_Details.{view} ..." in err
        assert any(line.startswith(f"reading Release_Details.{view}: done (") for line in err)
    assert "reading INFORMATION_SCHEMA.COLUMNS for 20 schema(s): done (" in "\n".join(err)
    assert "reading Release_Details.All_Available_Tables: done (86 rows, " in "\n".join(err)
    assert "checking 85 configured table(s)" in err


def test_the_generated_header_names_files_with_forward_slashes_on_windows():
    """On Windows, str(Path) uses backslashes, which made every generated file differ by OS."""
    from pathlib import PureWindowsPath

    from lds_reference_tools.generate import header

    text = header(PureWindowsPath("config/ukhd.yml"), PureWindowsPath("metadata/ukhd.json"))
    assert text == (
        "GENERATED by lds_reference_tools from config/ukhd.yml and metadata/ukhd.json: do not edit."
    )


def test_tables_of_one_configured_schema_in_different_physical_schemas(project):
    """UKHFD keeps most `ODS` tables in `ODS_Replica` but some in `ODS`: each model must read
    the schema its own table is in, so sources are declared per physical schema."""
    edit_csv(
        project / "views" / "All_Available_Tables.csv",
        "INFORMATION_SCHEMA_UKHD,Example_Lookups,Lookup_Shade_SCD,",
        "INFORMATION_SCHEMA_UKHD,Example_Replica,Lookup_Shade_SCD,",
    )
    edit_csv(
        project / "views" / "COLUMNS.csv",
        "Example_Lookups,dim_Lookup_Shade_SCD",
        "Example_Replica,dim_Lookup_Shade_SCD",
    )
    assert refresh(project) == 0
    assert generate(project) == 0
    folder = project / "models/ukhd/example_lookups"
    shade = (folder / "example_lookups__lookup_shade.sql").read_text(encoding="utf-8")
    pair = (folder / "example_lookups__service_pair.sql").read_text(encoding="utf-8")
    assert "source('ukhd__example_replica', 'dim_Lookup_Shade_SCD')" in shade
    assert "source('ukhd__example_lookups', 'dim_Service_Pair_SCD')" in pair
    sources = {}
    for path in (project / "models/ukhd").rglob("*__sources.yml"):
        for source in yaml.safe_load(path.read_text(encoding="utf-8"))["sources"]:
            assert source["name"] not in sources, f"{source['name']} declared twice"
            sources[source["name"]] = (source["schema"], [t["name"] for t in source["tables"]])
    assert sources["ukhd__example_replica"] == ("Example_Replica", ["dim_Lookup_Shade_SCD"])
    assert sources["ukhd__example_lookups"] == ("Example_Lookups", ["dim_Service_Pair_SCD"])


def _move_shade_to(project: Path, schema: str) -> None:
    for view, old in (
        ("All_Available_Tables", "INFORMATION_SCHEMA_UKHD,Example_Lookups,Lookup_Shade_SCD,"),
        ("COLUMNS", "Example_Lookups,dim_Lookup_Shade_SCD"),
    ):
        edit_csv(project / "views" / f"{view}.csv", old, old.replace("Example_Lookups", schema))


def test_a_source_read_from_several_folders_is_declared_in_sources(project):
    _move_shade_to(project, "Data_Dictionary")
    assert refresh(project) == 0
    assert generate(project) == 0
    root = project / "models/ukhd"
    declared = sorted(p.relative_to(root).as_posix() for p in root.rglob("*__sources.yml"))
    assert declared == [
        "_sources/_ukhd__data_dictionary__sources.yml",
        "bnf/_ukhd__bnf__sources.yml",
        "commissioner_assignment_method/_ukhd__commissioner_assignment_method__sources.yml",
        "dm_plus_d/_ukhd__dm_plus_d__sources.yml",
        "ebsx/_ukhd__ebsx__sources.yml",
        "ecds_tos/_ukhd__ecds_tos__sources.yml",
        "example_api/_ukhd__example_api__sources.yml",
        "example_lookups/_ukhd__example_lookups__sources.yml",
        "icd10/_ukhd__icd10__sources.yml",
        "msoa_names/_ukhd__msoa_names__sources.yml",
        "ods/_ukhd__ods__sources.yml",
        "ods/_ukhd__ods_replica__sources.yml",
        "ods_api/_ukhd__ods_api__sources.yml",
        "opcs4/_ukhd__opcs4__sources.yml",
        "ordnance_survey/_ukhd__ordnance_survey__sources.yml",
        "pb_r/_ukhd__pb_r__sources.yml",
        "pb_r_v2/_ukhd__pb_r_v2__sources.yml",
        "read_codes/_ukhd__read_codes__sources.yml",
        "snomed/_ukhd__snomed__sources.yml",
        "snomed_history_aid/_ukhd__snomed_history_aid__sources.yml",
    ]


def test_two_physical_schemas_making_one_source_is_an_error(project, capsys):
    _move_shade_to(project, "Example_Replica")
    assert refresh(project) == 0
    set_config(project, lambda d: d.update(schema_aliases={"Example_Replica": "example_lookups"}))
    assert generate(project) == 1
    err = capsys.readouterr().err
    assert (
        "source ukhd__example_lookups would read UKHFD schemas Example_Lookups, Example_Replica"
        in err
    )
    assert not (project / "models/ukhd").exists()


# --- source-only tables (`model: false`) ------------------------------------------------------

LINK = "Example_Api.Example_Link"


def test_refresh_reads_a_source_only_table_without_a_business_key(project):
    assert refresh(project) == 0
    link = snapshot(project)["tables"][LINK]
    assert link["object"] == "dim_Example_Link"
    assert link["business_key"] == []
    assert [c["name"] for c in link["columns"]] == ["register_id", "TargetExtension", "derived"]


def test_a_source_only_table_is_declared_with_its_columns_and_gets_no_model(project):
    refresh(project)
    assert generate(project) == 0
    folder = project / "models/ukhd/example_api"
    assert sorted(p.name for p in folder.iterdir()) == ["_ukhd__example_api__sources.yml"]
    source = yaml.safe_load((folder / "_ukhd__example_api__sources.yml").read_text("utf-8"))
    [declared] = source["sources"]
    assert (declared["name"], declared["schema"]) == ("ukhd__example_api", "Example_Api")
    [table] = declared["tables"]
    assert table["name"] == "dim_Example_Link"
    assert table["description"].startswith("Synthetic non-SCD view")
    assert table["config"]["meta"] == {
        "is_source_only": True,
        "licence": "Example Public Licence",
        "is_licence_even_more_care_required": False,
    }
    assert [(c["name"], c["data_type"]) for c in table["columns"]] == [
        ("register_id", "NUMBER"),
        ("TargetExtension", "TEXT"),
        ("derived", "BOOLEAN"),
    ]


def test_a_model_table_source_lists_no_columns(project):
    refresh(project)
    generate(project)
    path = project / "models/ukhd/example_lookups/_ukhd__example_lookups__sources.yml"
    for table in yaml.safe_load(path.read_text("utf-8"))["sources"][0]["tables"]:
        assert "columns" not in table


def test_a_discontinued_source_only_table_is_refused(project):
    edit_csv(
        project / "views" / "All_Available_Tables.csv",
        "ODS_API table.,https://example.org/api,Example Public Licence,Synthetic,FALSE",
        "ODS_API table.,https://example.org/api,Example Public Licence,Synthetic,TRUE",
    )
    refresh(project)
    assert generate(project) == 1


def test_history_needs_a_model(project, capsys):
    set_config(project, lambda d: d["tables"][-1].update(history=True))
    assert generate(project) == 1
    assert "`history: true` needs a model" in capsys.readouterr().err


# --- business_key in config -------------------------------------------------------------------


def _drop_shade_key(project: Path) -> None:
    edit_csv(
        project / "views" / "SCD_Business_Key_Columns.csv",
        "Example_Lookups,Lookup_Shade_SCD,[Unique_Column],\n",
        "",
    )


def test_a_table_without_a_key_row_says_how_to_configure_one(project, capsys):
    _drop_shade_key(project)
    assert refresh(project) == 1
    assert "no row in SCD_Business_Key_Columns; set `business_key`" in capsys.readouterr().err


def test_business_key_in_config_stands_in_for_a_missing_key_row(project):
    _drop_shade_key(project)
    set_config(project, lambda d: d["tables"][1].update(business_key=["CD"]))
    assert refresh(project) == 0
    assert snapshot(project)["tables"]["Example_Lookups.Lookup_Shade_SCD"]["business_key"] == ["CD"]
    assert generate(project) == 0


def test_business_key_in_config_differing_from_ukhfd_is_an_error(project, capsys):
    set_config(project, lambda d: d["tables"][1].update(business_key=["CD"]))
    assert refresh(project) == 1
    assert "UKHFD's key is ['Unique_Column']" in capsys.readouterr().err


@pytest.mark.parametrize("key", [[], "CD", ["A", "B", "C"]])
def test_business_key_must_be_a_list_of_one_or_two_columns(project, capsys, key):
    set_config(project, lambda d: d["tables"][1].update(business_key=key))
    assert generate(project) == 1
    assert "`business_key` must list one or two columns" in capsys.readouterr().err


# --- schema_layouts ---------------------------------------------------------------------------

WARD = "models/ukhd/data_dictionary/data_dictionary__example_ward_type"
EMPTY_PARTS = [
    "Sub_Code1_Text",
    "Sub_Code2_Text",
    "Sub_Code3_Text",
    "Major_Category",
    "Sub1_Description",
    "Sub2_Description",
    "Sub3_Description",
]


def _model(project: Path, path: str) -> dict:
    return yaml.safe_load((project / f"{path}.yml").read_text(encoding="utf-8"))["models"][0]


def test_a_schema_layout_renames_drops_and_rekeys_a_schema_s_tables(project):
    refresh(project)
    assert generate(project) == 0
    model = _model(project, WARD)
    assert [c["name"] for c in model["columns"]] == [
        "code",
        "description",
        "short_description",
        "category",
        "notes",
        "valid_from",
        "valid_to",
        "is_in_source",
        "effective_from",
    ]
    assert model["data_tests"] == [
        {"lds_reference.unique_key": {"arguments": {"columns": ["code"]}}}
    ]
    meta = model["config"]["meta"]
    assert meta["business_key"] == ["code"]
    assert meta["dropped_columns"] == [
        "Attr_Name",
        *EMPTY_PARTS[:3],
        "Major_Category",
        *EMPTY_PARTS[4:],
        "Unique_Column",
    ]
    assert "business_key_built_from" not in meta
    columns = {c["name"]: c for c in model["columns"]}
    assert columns["code"]["config"] == {"meta": {"source_column": "Main_Code_Text"}}
    assert columns["code"]["description"] == "The code, as the NHS Data Dictionary gives it."
    sql = (project / f"{WARD}.sql").read_text(encoding="utf-8")
    assert "key=['Main_Code_Text']" in sql
    assert (
        "blank_as_null=['Main_Description', 'Main_Description_60_Chars', 'Category', 'Notes']"
        in sql
    )
    history = _model(project, f"{WARD}__history")
    assert history["data_tests"][0] == {
        "lds_reference.unique_key": {"arguments": {"columns": ["code", "effective_from"]}}
    }


def test_tables_of_other_schemas_keep_their_columns(project):
    refresh(project)
    generate(project)
    sql = (project / "models/ukhd/example_lookups/example_lookups__lookup_shade.sql").read_text(
        encoding="utf-8"
    )
    assert "['Unique_Column', 'unique_column']" in sql
    assert "blank_as_null" not in sql
    assert (
        "dropped_columns"
        not in _model(project, "models/ukhd/example_lookups/example_lookups__lookup_shade")[
            "config"
        ]["meta"]
    )


def test_columns_dropped_while_empty_are_checked_on_the_source(project):
    refresh(project)
    generate(project)
    path = project / "models/ukhd/data_dictionary/_ukhd__data_dictionary__sources.yml"
    [table] = yaml.safe_load(path.read_text("utf-8"))["sources"][0]["tables"]
    assert table["data_tests"] == [
        {
            "lds_reference.columns_are_empty": {
                "arguments": {"columns": EMPTY_PARTS},
                "config": {"severity": "warn"},
            }
        }
    ]
    shades = project / "models/ukhd/example_lookups/_ukhd__example_lookups__sources.yml"
    for table in yaml.safe_load(shades.read_text("utf-8"))["sources"][0]["tables"]:
        assert "data_tests" not in table


def test_a_layout_key_outside_ukhfd_s_key_is_refused(project, capsys):
    refresh(project)
    set_config(
        project, lambda d: d["schema_layouts"]["Data_Dictionary"].update(business_key=["Notes"])
    )
    assert generate(project) == 1
    assert (
        "Data_Dictionary.Example_Ward_Type_SCD: the layout's business key column `Notes` is "
        "neither UKHFD's key nor a column UKHFD builds it from"
    ) in capsys.readouterr().err


def test_a_layout_key_column_the_table_lacks_is_refused(project, capsys):
    refresh(project)
    _break(
        project,
        "Data_Dictionary.Example_Ward_Type_SCD",
        lambda t, d: t.update(columns=[c for c in t["columns"] if c["name"] != "Main_Code_Text"]),
    )
    assert generate(project) == 1
    assert "business key column `Main_Code_Text` is not among its columns" in (
        capsys.readouterr().err
    )


def test_columns_column_order_leaves_out_follow_in_ukhfd_s_order(project):
    refresh(project)
    set_config(
        project,
        lambda d: d["schema_layouts"]["Data_Dictionary"].update(column_order=["notes", "code"]),
    )
    assert generate(project) == 0
    assert [c["name"] for c in _model(project, WARD)["columns"]] == [
        "notes",
        "code",
        "valid_from",
        "valid_to",
        "category",
        "description",
        "short_description",
        "is_in_source",
        "effective_from",
    ]


def test_a_column_order_naming_a_column_the_table_lacks_is_refused(project, capsys):
    refresh(project)
    set_config(
        project,
        lambda d: d["schema_layouts"]["Data_Dictionary"]["column_order"].append("attr_name"),
    )
    assert generate(project) == 1
    assert (
        "Data_Dictionary.Example_Ward_Type_SCD: `column_order` names `attr_name`, which is not "
        "among the columns it presents"
    ) in capsys.readouterr().err


def _layout(change):
    return lambda d: change(d["schema_layouts"]["Data_Dictionary"])


@pytest.mark.parametrize(
    ("change", "message"),
    [
        (_layout(lambda layout: layout.update(drop=["X"])), "unknown setting(s) ['drop']"),
        (
            _layout(lambda layout: layout["drop_columns"].append("Main_Code_Text")),
            "`Main_Code_Text` is the business key, so it can't be dropped",
        ),
        (
            _layout(lambda layout: layout["drop_columns"].append("Main_Description")),
            "`Main_Description` is both renamed and dropped",
        ),
        (
            _layout(lambda layout: layout["drop_columns"].append("Sub_Code1_Text")),
            "`Sub_Code1_Text` is in both `drop_columns` and `drop_empty_columns`",
        ),
        (
            _layout(lambda layout: layout.update(business_key="Main_Code_Text")),
            "`business_key` must list one or two columns",
        ),
        (
            _layout(lambda layout: layout.update(drop_columns="Attr_Name")),
            "`drop_columns` must be a list",
        ),
        (
            _layout(lambda layout: layout.update(column_order="code")),
            "`column_order` must be a list",
        ),
        (
            _layout(lambda layout: layout["column_order"].append("code")),
            "`column_order` names `code` twice",
        ),
        (
            _layout(lambda layout: layout.update(is_blank_text_null="yes")),
            "`is_blank_text_null` must be true or false",
        ),
    ],
)
def test_schema_layout_errors(project, capsys, change, message):
    set_config(project, change)
    assert generate(project) == 1
    assert message in capsys.readouterr().err
