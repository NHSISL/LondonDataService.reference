-- opcs4__procedure matches its expected rows (seeds/expected/expected_opcs4__procedure.csv).
{{ assert_rows_equal(ref('opcs4__procedure'), ref('expected_opcs4__procedure')) }}
