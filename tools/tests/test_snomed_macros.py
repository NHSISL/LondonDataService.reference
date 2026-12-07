"""macros/snomed.sql, rendered with Jinja: the SQL it writes for a given setting."""

from pathlib import Path

import jinja2
import pytest

REPO = Path(__file__).resolve().parents[2]


class CompilerError(Exception):
    pass


def closure(max_depth) -> str:
    """Render snomed_transitive_closure with var lds_reference_snomed_max_depth set."""

    def raise_compiler_error(message):
        raise CompilerError(message)

    source = (REPO / "macros" / "snomed.sql").read_text(encoding="utf-8")
    module = (
        jinja2.Environment()
        .from_string(source)
        .make_module(
            {
                "var": lambda name, default=None: (
                    max_depth if name == "lds_reference_snomed_max_depth" else default
                ),
                "exceptions": {"raise_compiler_error": raise_compiler_error},
            }
        )
    )
    return str(module.snomed_transitive_closure("is_a"))


def test_closure_unions_one_step_per_level_of_depth():
    sql = closure(3)
    assert "step_3 as (" in sql
    assert "step_4" not in sql
    assert sql.count("select sub_type_id, super_type_id from step_") == 3


def test_depth_of_one_is_the_relationships_themselves():
    sql = closure(1)
    assert "step_2" not in sql
    assert "select sub_type_id, super_type_id from step_1\n)" in sql


@pytest.mark.parametrize("max_depth", [0, -1, "0"])
def test_a_depth_below_one_is_refused_naming_the_setting(max_depth):
    # Without the check, 0 wrote `closure as ()`, a syntax error that hid the cause.
    with pytest.raises(CompilerError, match="lds_reference_snomed_max_depth"):
        closure(max_depth)


@pytest.mark.parametrize("max_depth", ["forty", None, 2.5, "2.5"])
def test_a_depth_that_is_not_a_whole_number_is_refused(max_depth):
    with pytest.raises(CompilerError, match="lds_reference_snomed_max_depth"):
        closure(max_depth)


@pytest.mark.parametrize("max_depth", [40, "40", 40.0])
def test_a_whole_number_is_accepted_however_it_is_written(max_depth):
    assert "step_40 as (" in closure(max_depth)
