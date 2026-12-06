-- e_referral__service_clinic_type matches its expected rows (seeds/expected/expected_e_referral__service_clinic_type.csv).
{{ assert_rows_equal(ref('e_referral__service_clinic_type'), ref('expected_e_referral__service_clinic_type')) }}
