-- organisation__successor matches its expected rows (seeds/expected/expected_organisation__successor.csv).
{{ assert_rows_equal(ref('organisation__successor'), ref('expected_organisation__successor')) }}
