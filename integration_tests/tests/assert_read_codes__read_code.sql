-- read_codes__read_code matches its expected rows (seeds/expected/expected_read_codes__read_code.csv).
{{ assert_rows_equal(ref('read_codes__read_code'), ref('expected_read_codes__read_code')) }}
