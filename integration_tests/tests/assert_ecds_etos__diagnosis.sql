-- ecds_etos__diagnosis matches its expected rows (seeds/expected/expected_ecds_etos__diagnosis.csv).
{{ assert_rows_equal(ref('ecds_etos__diagnosis'), ref('expected_ecds_etos__diagnosis')) }}
