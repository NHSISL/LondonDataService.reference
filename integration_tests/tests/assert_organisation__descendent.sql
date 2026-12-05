-- organisation__descendent matches its expected rows (seeds/expected/expected_organisation__descendent.csv).
{{ assert_rows_equal(ref('organisation__descendent'), ref('expected_organisation__descendent')) }}
