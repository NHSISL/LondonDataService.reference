-- hrg__trim_point matches its expected rows (seeds/expected/expected_hrg__trim_point.csv).
{{ assert_rows_equal(ref('hrg__trim_point'), ref('expected_hrg__trim_point')) }}
