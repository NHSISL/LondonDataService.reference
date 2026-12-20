import json

import yaml
from lds_reference_tools.cli import main
from lds_reference_tools.docs_catalog import add_types_to_yaml


def _catalog():
    def table(columns):
        return {
            "metadata": {"type": "BASE TABLE", "schema": "s", "name": "n", "database": "x"},
            "columns": {
                c: {"type": t, "index": i, "name": c, "comment": None}
                for i, (c, t) in enumerate(columns.items(), 1)
            },
            "stats": {},
            "unique_id": None,
        }

    return {
        "metadata": {},
        "nodes": {
            "model.lds_reference.snomed__concept": table(
                {"concept_id": "BIGINT", "term": "VARCHAR", "not_described": "DATE"}
            ),
            "seed.lds_reference.lookups__role": table({"role_code": "VARCHAR"}),
            "model.lds_reference_integration_tests.snomed__other": table({"x": "INTEGER"}),
        },
        "sources": {"source.lds_reference.ukhd__snomed.concept": table({"Id": "BIGINT"})},
    }


def _project(tmp_path):
    (tmp_path / "models" / "snomed").mkdir(parents=True)
    (tmp_path / "seeds").mkdir()
    (tmp_path / "models" / "snomed" / "_models.yml").write_text(
        """# A comment.
version: 2
models:
  - name: snomed__concept
    description: '{{ doc("concept") }}'
    columns:
      - name: CONCEPT_ID
        description: The id.
      - name: term
        data_type: TEXT
  - name: snomed__other
    columns:
      - name: x
"""
    )
    (tmp_path / "models" / "snomed" / "_sources.yml").write_text(
        """version: 2
sources:
  - name: ukhd__snomed
    tables:
      - name: concept
        columns:
          - name: Id
"""
    )
    (tmp_path / "seeds" / "_seeds.yml").write_text(
        """version: 2
seeds:
  - name: lookups__role
    columns:
      - name: role_code
"""
    )
    return tmp_path


def test_adds_each_described_columns_type_without_replacing_a_declared_one(tmp_path):
    project = _project(tmp_path)

    changed = add_types_to_yaml(project, _catalog())

    models = yaml.safe_load((project / "models" / "snomed" / "_models.yml").read_text())
    concept, other = models["models"]
    assert concept["description"] == '{{ doc("concept") }}'
    assert concept["columns"] == [
        {"name": "CONCEPT_ID", "description": "The id.", "data_type": "BIGINT"},
        {"name": "term", "data_type": "TEXT"},
    ]
    # Another project's model of the same name, and sources, are left alone.
    assert other["columns"] == [{"name": "x"}]
    sources = (project / "models" / "snomed" / "_sources.yml").read_text()
    assert "data_type" not in sources
    seeds = yaml.safe_load((project / "seeds" / "_seeds.yml").read_text())
    assert seeds["seeds"][0]["columns"] == [{"name": "role_code", "data_type": "VARCHAR"}]
    assert sorted(p.relative_to(project).as_posix() for p in changed) == [
        "models/snomed/_models.yml",
        "seeds/_seeds.yml",
    ]


def test_cli_adds_types(tmp_path):
    project = _project(tmp_path / "project")
    (tmp_path / "catalog.json").write_text(json.dumps(_catalog()))

    code = main(
        [
            "--project-dir",
            str(project),
            "docs-types",
            "--test-catalog",
            str(tmp_path / "catalog.json"),
        ]
    )

    assert code == 0
    assert "BIGINT" in (project / "models" / "snomed" / "_models.yml").read_text()
