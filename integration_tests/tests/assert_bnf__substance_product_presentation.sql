-- bnf__substance_product_presentation matches its expected rows (seeds/expected/expected_bnf__substance_product_presentation.csv).
{{ assert_rows_equal(ref('bnf__substance_product_presentation'), ref('expected_bnf__substance_product_presentation')) }}
