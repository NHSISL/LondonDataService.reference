-- example_lookups__service_pair matches its expected rows (seeds/expected/expected_example_lookups__service_pair.csv).
{{ assert_rows_equal(ref('example_lookups__service_pair'), ref('expected_example_lookups__service_pair')) }}
