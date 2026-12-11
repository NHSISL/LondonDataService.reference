-- icd10__diagnosis matches its expected rows (seeds/expected/expected_icd10__diagnosis.csv).
{{ assert_rows_equal(ref('icd10__diagnosis'), ref('expected_icd10__diagnosis')) }}
