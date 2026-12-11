{% docs bnf_name %}
Its name: the one most of NHSBSA's rows for the code give (as ETL01), then the latest, then the
first alphabetically, with runs of spaces made one.
{% enddocs %}

{% docs bnf_is_in_source %}
Whether any of NHSBSA's rows with the code is still in UKHFD's latest load. ETL01 kept codes no
longer in the source, and so does this model.
{% enddocs %}
