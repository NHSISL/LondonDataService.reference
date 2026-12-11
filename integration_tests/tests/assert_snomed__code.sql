-- snomed__code matches its expected rows (seeds/expected/expected_snomed__code.csv).
{{ assert_rows_equal(ref('snomed__code'), ref('expected_snomed__code')) }}
