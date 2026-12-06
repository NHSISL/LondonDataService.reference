-- snomed__concept matches its expected rows (seeds/expected/expected_snomed__concept.csv).
{{ assert_rows_equal(ref('snomed__concept'), ref('expected_snomed__concept')) }}
