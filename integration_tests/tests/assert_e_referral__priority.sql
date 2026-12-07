-- e_referral__priority matches its expected rows (seeds/expected/expected_e_referral__priority.csv).
{{ assert_rows_equal(ref('e_referral__priority'), ref('expected_e_referral__priority')) }}
