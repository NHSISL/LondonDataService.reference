-- snomed_reporting_model__sct_query_closure matches its expected rows (seeds/expected/expected_snomed_reporting_model__sct_query_closure.csv).
{{ assert_rows_equal(ref('snomed_reporting_model__sct_query_closure'), ref('expected_snomed_reporting_model__sct_query_closure')) }}
