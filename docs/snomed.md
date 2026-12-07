# SNOMED CT: NHS Digital's reporting model

UKHD's SNOMED tables are presented as they are by the generated models in `models/ukhd/snomed/`
and `models/ukhd/snomed_history_aid/`. ETL01's `Publish.NHSD_SnomedReportingModel_*` procedures
also reshaped them into NHS Digital's SNOMED CT reporting model. The hand-written models in
`models/snomed_reporting_model/` do the same, in schema `snomed_reporting_model`, named without
the model's `snomed_reporting_model__` ([names](design.md#names-in-snowflake)). Column names are
snake_case (`effective_time`, `ref_set_id`); booleans are `is_…`.

| Model | From | ETL01 `NHSD_SnomedReportingModel.` |
|---|---|---|
| `snomed_reporting_model__sct_concept` | `snomed__concepts` | `SCT_Concept` |
| `snomed_reporting_model__sct_description` | `snomed__descriptions`, `snomed__ref_set_language` | `SCT_Description` |
| `snomed_reporting_model__sct_history` | `snomed_history_aid__history_substitution_table_concepts` | `SCT_History` |
| `snomed_reporting_model__sct_query` | `snomed_history_aid__query_table_core_uk` | `SCT_Query` |
| `snomed_reporting_model__sct_refset_lang` | `snomed__ref_set_language` | `SCT_RefSet_Lang` |
| `snomed_reporting_model__sct_refset_simple` | `snomed__ref_set_simple` | `SCT_RefSet_Simple` |
| `snomed_reporting_model__sct_relationship` | `snomed__relationships` | `SCT_Relationship` |
| `snomed_reporting_model__sct_transitive_closure` | `snomed__relationships` | `SCT_Transitive_Closure` |

`effective_time` is the release date at the end of UKHD's `Source_File`
(`..._20240410.txt`), as ETL01 read it; null if the name doesn't end `_YYYYMMDD.txt`.

## Description types

`sct_description.description_type` comes from the active rows still in UKHD's latest load of the UK clinical
(999001261000000100) and pharmacy (999000691000001104) language reference sets: `F` for a
preferred fully specified name, `P` for a preferred synonym, `S` for an acceptable synonym, null
otherwise. A description in both sets would appear twice; the model's unique test on `id` fails
if one does.

## The transitive closure

Every concept with each of its ancestors, through active IS-A (116680003) relationships still in
UKHD's latest load (one no longer there is left out even if its last version was active; every
relationship stays in `sct_relationship`). ETL01
used a recursive query over every path; this is built a step at a time, each step the distinct
pairs one relationship further up, to `lds_reference_snomed_max_depth` steps (default 40;
SNOMED's longest chain is far shorter). The test `snomed_closure_is_complete` fails if a pair is
missing, which would mean more steps are needed.

ETL01's query also left two kinds of extra row: the root concept (138875005) with super type
`-1`, and each top-level concept (a child of the root) with itself as super type. They are kept
for parity while `lds_reference_snomed_closure_etl01_rows` is true (open question Q21).

## Differences from ETL01

- ETL01's merges inserted new rows and updated only `EffectiveTime` afterwards, so a later
  change to, say, `Active` never reached its tables. These models are rebuilt from the current
  version of each row, so they have every change.
- `SCT_History` and `SCT_Query` were merged on a key that left rows of the same pair unchanged;
  here they are as UKHD has them.
