{% docs ods_legal_start_date %}
Start of the legal period ODS gives (its `Legal` date).
{% enddocs %}

{% docs ods_legal_end_date %}
End of the legal period ODS gives; empty while open.
{% enddocs %}

{% docs ods_operational_start_date %}
Start of the operational period ODS gives (its `Operational` date).
{% enddocs %}

{% docs ods_operational_end_date %}
End of the operational period ODS gives; empty while open.
{% enddocs %}

{% docs ods_start_date %}
The legal start where there is one, else the operational start (as ETL01).
{% enddocs %}

{% docs ods_end_date %}
The legal end where there is one, else the operational end; empty while open (as ETL01).
{% enddocs %}

{% docs tree_relationship_type %}
How the child is linked to the parent: an ODS relationship code (`Rel_Id`, such as RE4 "is
commissioned by" or RE6 "is operated by"), `SU1` (succession: an organisation under its final
successor), `HO1` (hosting: a hosted provider under its host commissioner), `ALT` (the parent's
code + 00) or `SELF` (an organisation as its own descendent, at depth 0).
{% enddocs %}
