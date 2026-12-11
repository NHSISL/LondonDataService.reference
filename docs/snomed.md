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
| `snomed_reporting_model__sct_query_closure` | `sct_transitive_closure`, `sct_query` | None: added ([below](#finding-inactive-descendants)) |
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

## Finding inactive descendants

When a concept is made inactive its IS-A relationships are too, so it drops out of the transitive
closure, and a search for a concept and its descendants misses records coded with it. NHS
Digital's Query Table (`SCT_Query`) holds those concepts: it is shaped as the closure, each
inactive concept with every active ancestor, not just the nearest (in December 2026 a median of 35
ancestors each). NHS England's *Terminology Database Tables, SNOMED CT in Primary Care* (2022)
advises using the two together: filter each on the concept searched for, and union the results.

`snomed_reporting_model__sct_query_closure` is that union, as a view: the closure's rows
(`is_from_query_table` false, `provenance` null) and every row of the Query Table
(`is_from_query_table` true). Not only the rows UKHD flags as in its latest load, unlike the
closure's relationships: it flags few of this table's rows (18,432 of 42,781,136 in December 2026),
so the flag doesn't say which pairs NHS Digital still publishes. A concept's descendants, active
and inactive:

```sql
select sub_type_id
from snomed_reporting_model.sct_query_closure
where super_type_id = 195967001  -- |Asthma (disorder)|
```

Every `provenance` is kept: 0 means the pair is always true, 1 usually true, 2 only approximately
known, 3 that the inactive concept had several meanings. Add `and coalesce(provenance, 0) <= 1`
(say) to leave out the less certain pairs. The closure does not pair a concept with itself (but
for ETL01's extra rows): add the concept searched for if it is wanted too.

UKHD's Query Table appears to be from an older SNOMED release than its concept table (not yet
checked against their release dates): in December 2026, 118,787 of its 215,237 super types were
concepts the current release has made inactive, so they are not in the closure. Its rows are kept as NHS Digital published them; an inactive concept is
not also linked to the ancestors its super types have in the current hierarchy.

## Differences from ETL01

- ETL01's merges inserted new rows and updated only `EffectiveTime` afterwards, so a later
  change to, say, `Active` never reached its tables. These models are rebuilt from the current
  version of each row, so they have every change.
- `SCT_History` and `SCT_Query` were merged on a key that left rows of the same pair unchanged;
  here they are as UKHD has them.

## ETL01's SNOMED tables

ETL01 also built its own SNOMED tables (`Snomed.Code`, `Concept`, `Description` and the `Meta`
tables its `_Custom_Snomed` procedures filled). The hand-written models in `models/snomed/`
rebuild them in schema `snomed`, keyed by SNOMED ids instead of surrogate keys.

| Model | Table | ETL01 | One row per |
|---|---|---|---|
| `snomed__concept` | `snomed.concept` | `Snomed.Concept` | Concept, with its preferred term |
| `snomed__description` | `snomed.description` | `Snomed.Description` | Description, with one language reference set |
| `snomed__code` | `snomed.code` | `Snomed.Code` | SNOMED id used in the current tables |
| `snomed__metadata_concept` | `snomed.metadata_concept` | `Meta.SnomedModule`, `SnomedDefinitionStatus`, `SnomedConceptType` | Module, definition status or description type |

- Where these models choose between rows, a row counts as active only if its last version was
  active and it is still in UKHD's latest load.
- A description's language reference set: an active membership first, then DM+D
  (999000671000001103), UK clinical (999001261000000100), UK pharmacy (999000691000001104),
  British English (900000000000508004), American English (900000000000509007), then any other by
  id (macro `snomed_language_ref_set_order`).
- A concept's preferred term is a synonym (900000000000013009) preferred (900000000000548007) in
  its description's reference set: an active description first, then by that order, then the
  lowest id. As ETL01, the membership itself need not be active or still loaded (owner's
  decision, [open-questions.md](open-questions.md#resolved)). `definition_status` is the
  preferred term of its definition status concept.
- `snomed__code` is every id in the concepts, descriptions, relationships, stated relationships
  and text definitions, the ids they refer to included.
- `snomed__metadata_concept` names each module, definition status and description type by its
  active fully specified name (from descriptions and text definitions); `short_term` drops
  `SNOMED CT ` and is cut to 50 characters, as ETL01's `Meta` tables.

`SNOMED.Stated_Relationship_SCD` and `Text_Definition_SCD` are configured as sources for these.
