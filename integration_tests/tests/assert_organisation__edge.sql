-- organisation__edge matches its expected rows (seeds/expected/expected_organisation__edge.csv).
{{ assert_rows_equal(ref('organisation__edge'), ref('expected_organisation__edge')) }}
