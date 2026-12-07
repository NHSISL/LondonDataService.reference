-- e_referral__organisation_organisation_role matches its expected rows (seeds/expected/expected_e_referral__organisation_organisation_role.csv).
{{ assert_rows_equal(ref('e_referral__organisation_organisation_role'), ref('expected_e_referral__organisation_organisation_role')) }}
