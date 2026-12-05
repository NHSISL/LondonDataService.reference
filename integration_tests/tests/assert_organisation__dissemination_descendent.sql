-- organisation__dissemination_descendent matches its expected rows (seeds/expected/expected_organisation__dissemination_descendent.csv).
{{ assert_rows_equal(ref('organisation__dissemination_descendent'), ref('expected_organisation__dissemination_descendent')) }}
