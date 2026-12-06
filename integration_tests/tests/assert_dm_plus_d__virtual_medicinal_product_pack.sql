-- dm_plus_d__virtual_medicinal_product_pack matches its expected rows (seeds/expected/expected_dm_plus_d__virtual_medicinal_product_pack.csv).
{{ assert_rows_equal(ref('dm_plus_d__virtual_medicinal_product_pack'), ref('expected_dm_plus_d__virtual_medicinal_product_pack')) }}
