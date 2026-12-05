-- organisation__organisation matches its expected rows (seeds/expected/expected_organisation__organisation.csv).
{{ assert_rows_equal(ref('organisation__organisation'), ref('expected_organisation__organisation')) }}
