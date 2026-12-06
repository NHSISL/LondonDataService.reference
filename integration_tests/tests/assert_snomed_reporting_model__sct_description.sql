-- snomed_reporting_model__sct_description matches its expected rows (seeds/expected/expected_snomed_reporting_model__sct_description.csv).
{{ assert_rows_equal(ref('snomed_reporting_model__sct_description'), ref('expected_snomed_reporting_model__sct_description')) }}
