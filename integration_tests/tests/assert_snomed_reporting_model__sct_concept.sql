-- snomed_reporting_model__sct_concept matches its expected rows (seeds/expected/expected_snomed_reporting_model__sct_concept.csv).
{{ assert_rows_equal(ref('snomed_reporting_model__sct_concept'), ref('expected_snomed_reporting_model__sct_concept')) }}
