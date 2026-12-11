-- postcode__postcode matches its expected rows (seeds/expected/expected_postcode__postcode.csv).
{{ assert_rows_equal(ref('postcode__postcode'), ref('expected_postcode__postcode')) }}
