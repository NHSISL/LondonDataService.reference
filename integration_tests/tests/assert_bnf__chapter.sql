-- bnf__chapter matches its expected rows (seeds/expected/expected_bnf__chapter.csv).
{{ assert_rows_equal(ref('bnf__chapter'), ref('expected_bnf__chapter')) }}
