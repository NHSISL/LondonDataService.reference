import pytest
from lds_reference_tools.naming import snake_case, strip_brackets


@pytest.mark.parametrize(
    ("name", "expected"),
    [
        ("Main_Code_Text", "main_code_text"),
        ("personFamilyName", "person_family_name"),
        ("HRGCode", "hrg_code"),
        ("LSOA11CD", "lsoa11cd"),
        ("Grid_Ref_Northing_1m", "grid_ref_northing_1m"),
        ("DMPlusD", "dm_plus_d"),
        ("CD", "cd"),
        (
            "Accident_And_Emergency_Department_Type_SCD",
            "accident_and_emergency_department_type_scd",
        ),
        ("Sub Code (1)", "sub_code_1"),
        ("_FIVETRAN_SYNCED", "fivetran_synced"),
    ],
)
def test_snake_case(name, expected):
    assert snake_case(name) == expected


def test_strip_brackets():
    assert strip_brackets(" [Unique_Column] ") == "Unique_Column"
    assert strip_brackets("Code") == "Code"
