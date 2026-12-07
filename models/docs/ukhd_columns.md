{% docs is_in_source %}
Whether the record is still in the latest file UKHD loaded from its supplier (true), or has
since gone from it (false). A record that has gone is kept, with the last values the supplier
gave, so that older data using its code can still be decoded. Filter on this column to list
only codes in use. From UKHD's `In_Source_Table` or `In_Source_Data` column.
{% enddocs %}

{% docs effective_from %}
When UKHD started holding this version of the record: the date its load saw the change. This is
**not** when the code became valid (see `valid_from` where the table has one).

A record's first version has no start date in UKHD; it is shown as the configured open start
(`lds_reference_open_start`, by default 1900-01-01), meaning "since before UKHD's history".
{% enddocs %}

{% docs effective_to %}
When UKHD stopped holding this version: the `effective_from` of the record's next version, so
versions meet with no gap or overlap. The period is half-open: a moment `t` falls in this
version when `effective_from <= t and t < effective_to`.

The latest version has no end; it is shown as the configured open end
(`lds_reference_open_end`, by default 9999-12-31). UKHD's own end dates (one tick before the
next start, such as `23:59:59.997`) are not used.
{% enddocs %}

{% docs is_latest %}
Whether this is the record's latest version in UKHD: exactly one per business key. The latest
version of a record that has gone from the supplier's file is still the latest, with
`is_in_source` false.
{% enddocs %}

{% docs valid_from %}
When the NHS Data Dictionary says this code became valid. This is the code's own validity,
decided by the Data Dictionary, and differs from `effective_from` (when UKHD's copy changed).
To ask "what did this code mean on a date", use `valid_from` and `valid_to`.
{% enddocs %}

{% docs valid_to %}
When the NHS Data Dictionary says this code stopped being valid (empty while it is valid). This
is the code's own validity, and differs from `effective_to` (when UKHD's copy changed).
{% enddocs %}

{% docs unique_column %}
UKHD's business key for the table, built by UKHD from other columns: for Data Dictionary tables,
`Attr_Name`, `Main_Code_Text` and the three sub-codes joined with `_` (the model's YAML lists the
columns under `config.meta.business_key_built_from`).
{% enddocs %}

{% docs snomed_effective_time %}
The SNOMED CT release the row comes from: the date at the end of UKHD's `Source_File` (the
release file's name, `..._YYYYMMDD.txt`), as ETL01 derived it. Null if the name doesn't end that
way.
{% enddocs %}
