# ICD-10 and OPCS-4

The hand-written models `icd10__diagnosis` (table `icd10.diagnosis`) and `opcs4__procedure` (table
`opcs4.procedure`, [names](design.md#names-in-snowflake)) rebuild ETL01's `dbo.Diagnosis` and
`dbo.Procedure`, keyed by code instead of ETL01's surrogate keys. Their sources (`model: false`):

| UKHFD table | For |
|---|---|
| `ICD10.Codes_And_Titles_And_MetaData` | `icd10__diagnosis` |
| `OPCS4.Codes_And_Titles` | `opcs4__procedure`: codes and titles |
| `OPCS4.Meta_Data` | `opcs4__procedure`: sex, method of delivery and status fields |
| `OPCS4.OPCS4_Chapter` | `opcs4__procedure`: chapter names |
| `OPCS4.Codes_With_Chapters_And_SubChapters_SCD` | `opcs4__procedure`: each 3-character code's chapter and subchapter |

## One row per code

UKHFD's tables hold each code once for each version of the classification. ETL01 read its own
intermediate `dbo.ICD10` and `dbo.OPCS4` tables, whose loaders are not among the procedures seen,
so how it chose one row per code is not known. The models take each code's row with the latest
`Effective_From`, then the latest version (open question Q31, [placeholders](placeholders.md)).

## `icd10__diagnosis`

| Column | From |
|---|---|
| `code` | `Alt_Code` (without the dot, `A000`) |
| `code_with_decimal` | `Code` (`A00.0`) |
| `description` | `Description`, then the modifiers in brackets, as ETL01 |
| `short_description`, `modifiers` | `Description`; `Modifier_4` and `Modifier_5`, joined by ` AND ` |
| `chapter_number`, `chapter` | `Chapter_Number`, `Chapter_Description`; `No Chapter (ICD-10 2000)` for a code from before 2012-04-01, as ETL01 |
| `subchapter` | `Category_1_Description` |
| `category` | The description of the 3-character code it belongs to |
| `gender_mask`, `min_age`, `max_age` | As UKHFD gives them |
| `icd_version`, `effective_from`, `effective_to` | The row used |

## `opcs4__procedure`

| Column | From |
|---|---|
| `code`, `code_with_decimal`, `description` | `Code_Without_Decimal`, `Code_With_Decimal`, `Title` |
| `chapter_code`, `chapter` | The chapter of its 3-character code ([chapters](#chapters)); that chapter's `OPCS4_Chapter_Description` |
| `subchapter` | Its 3-character code's `OPCS4_SubChapter_Description`, as UKHFD gives it (with its code ranges) |
| `category` | The title of the 3-character code it belongs to (ETL01 filled a missing category from it) |
| `status_of_operation`, `sex_absolute`, `sex_scrutiny`, `method_of_delivery_code`, `selection_indicators` | `Meta_Data`, matched on the code with its dot, as UKHFD gives them |
| `opcs_version`, `effective_from`, `effective_to` | The row used |

### Chapters

A code's chapter is usually its first letter, but not for OPCS-4's overflow codes (`O01` to
`O56`): chapters that ran out of 3-character codes continue in `O`, so `O01` is in chapter `L`
(arteries and veins). There is no chapter `O`. Each code takes the chapter and subchapter of its
3-character code in `OPCS4.Codes_With_Chapters_And_SubChapters_SCD`, its latest version
(`Is_Latest`, then the latest snapshot), and its first letter where that table has no row for it.
The chapter's name is from `OPCS4.OPCS4_Chapter`, in title case as ETL01 showed it (the other
table spells chapters in capitals).

## Differences from ETL01

- ETL01's `dbo.Procedure` had five flags: whether the code is only a secondary code, only for
  females or males, or mainly for females or males. How they came from OPCS-4's metadata is in
  ETL01's intermediate loader, which is not among the procedures seen, so they are left out and
  the metadata fields they came from are given as UKHFD has them (open question Q30).
