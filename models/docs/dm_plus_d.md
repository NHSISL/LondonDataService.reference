{% docs dm_plus_d_bnf_code %}
The BNF code DM+D maps it to, as 8 digits: chapter, section, paragraph and subparagraph, 2 digits
each. The share holds it as a number, so its leading zero is restored.
{% enddocs %}

{% docs dm_plus_d_bnf_subparagraph_code %}
Its BNF subparagraph's 7-character code (the BNF code without its 7th digit), the code of a
subparagraph in `bnf__chapter`. It replaces ETL01's `SK_BNFChapterID`.
{% enddocs %}

{% docs dm_plus_d_combination_code %}
DM+D's combination code: 1 a combination (product or pack), 2 a component only of one; null if neither.
{% enddocs %}

{% docs dm_plus_d_is_in_source %}
Whether its row is still in UKHFD's latest DM+D load. ETL01 kept products no longer in the source,
and so does this model.
{% enddocs %}

{% docs dm_plus_d_effective_from %}
When its current version took effect in UKHFD.
{% enddocs %}
