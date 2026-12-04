-- data_dictionary__example_ward_type matches its expected rows (seeds/expected/expected_data_dictionary__example_ward_type.csv).
{{ assert_rows_equal(ref('data_dictionary__example_ward_type'), ref('expected_data_dictionary__example_ward_type')) }}
