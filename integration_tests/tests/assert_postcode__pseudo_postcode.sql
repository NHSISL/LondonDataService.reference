-- postcode__pseudo_postcode matches its expected rows (seeds/expected/expected_postcode__pseudo_postcode.csv).
{{ assert_rows_equal(ref('postcode__pseudo_postcode'), ref('expected_postcode__pseudo_postcode')) }}
