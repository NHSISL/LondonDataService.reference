-- snomed_reporting_model__sct_transitive_closure matches its expected rows (seeds/expected/expected_snomed_reporting_model__sct_transitive_closure.csv).
{{ assert_rows_equal(ref('snomed_reporting_model__sct_transitive_closure'), ref('expected_snomed_reporting_model__sct_transitive_closure')) }}
