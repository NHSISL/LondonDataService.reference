-- organisation__practice matches its expected rows (seeds/expected/expected_organisation__practice.csv).
{{ assert_rows_equal(ref('organisation__practice'), ref('expected_organisation__practice')) }}
