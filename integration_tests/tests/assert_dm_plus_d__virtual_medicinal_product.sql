-- dm_plus_d__virtual_medicinal_product matches its expected rows (seeds/expected/expected_dm_plus_d__virtual_medicinal_product.csv).
{{ assert_rows_equal(ref('dm_plus_d__virtual_medicinal_product'), ref('expected_dm_plus_d__virtual_medicinal_product')) }}
