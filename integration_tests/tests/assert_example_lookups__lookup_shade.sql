-- example_lookups__lookup_shade matches its expected rows (seeds/expected/expected_example_lookups__lookup_shade.csv).
{{ assert_rows_equal(ref('example_lookups__lookup_shade'), ref('expected_example_lookups__lookup_shade')) }}
