-- snomed__description matches its expected rows (seeds/expected/expected_snomed__description.csv).
{{ assert_rows_equal(ref('snomed__description'), ref('expected_snomed__description')) }}
