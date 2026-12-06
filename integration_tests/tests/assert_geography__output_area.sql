-- geography__output_area matches its expected rows (seeds/expected/expected_geography__output_area.csv).
{{ assert_rows_equal(ref('geography__output_area'), ref('expected_geography__output_area')) }}
