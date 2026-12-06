-- postcode__partial_postcode matches its expected rows (seeds/expected/expected_postcode__partial_postcode.csv).
{{ assert_rows_equal(ref('postcode__partial_postcode'), ref('expected_postcode__partial_postcode')) }}
