-- snomed__metadata_concept matches its expected rows (seeds/expected/expected_snomed__metadata_concept.csv).
{{ assert_rows_equal(ref('snomed__metadata_concept'), ref('expected_snomed__metadata_concept')) }}
