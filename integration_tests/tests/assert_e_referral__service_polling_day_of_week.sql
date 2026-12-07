-- e_referral__service_polling_day_of_week matches its expected rows (seeds/expected/expected_e_referral__service_polling_day_of_week.csv).
{{ assert_rows_equal(ref('e_referral__service_polling_day_of_week'), ref('expected_e_referral__service_polling_day_of_week')) }}
