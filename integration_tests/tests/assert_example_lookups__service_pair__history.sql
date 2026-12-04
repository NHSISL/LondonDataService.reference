-- example_lookups__service_pair__history matches its expected rows (seeds/expected/expected_example_lookups__service_pair__history.csv).
{{ assert_rows_equal(ref('example_lookups__service_pair__history'), ref('expected_example_lookups__service_pair__history')) }}
