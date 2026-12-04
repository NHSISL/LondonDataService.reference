-- data_dictionary__example_ward_type__history matches its expected rows (seeds/expected/expected_data_dictionary__example_ward_type__history.csv).
{{ assert_rows_equal(ref('data_dictionary__example_ward_type__history'), ref('expected_data_dictionary__example_ward_type__history')) }}
