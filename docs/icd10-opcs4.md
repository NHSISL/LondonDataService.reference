# ICD-10 and OPCS-4

ETL01's `dbo.Diagnosis` (ICD-10) and `dbo.Procedure` (OPCS-4) are to be rebuilt in
`models/icd10/` and `models/opcs4/` once a refresh brings their sources' columns into
`metadata/ukhd.json`. The sources are configured (`model: false`):

| UKHFD table | For |
|---|---|
| `ICD10.Codes_And_Titles_And_MetaData` | `dbo.Diagnosis` |
| `OPCS4.Codes_And_Titles` | `dbo.Procedure`: codes and titles |
| `OPCS4.Meta_Data` | `dbo.Procedure`: sex, method of delivery and status flags |
| `OPCS4.OPCS4_Chapter` | `dbo.Procedure`: chapter names |

UKHFD also has `OPCS4.Codes_With_Chapters_And_SubChapters_SCD`, which may hold the same in one
table (open question Q28).

## ETL01's rules

ETL01 read its own intermediate `dbo.ICD10` and `dbo.OPCS4` tables, loaded from the UKHD tables
above. The models will keep their columns, keyed by code:

- **Diagnosis:** code, alternative code (without the dot), the 4th and 5th character modifiers,
  chapter number and description (only for codes from 2012-04-01 on; earlier codes have
  `No Chapter (ICD-10 2000)`), category (the 3-character code's description), the sex the code
  is for, and the minimum and maximum ages.
- **Procedure:** code, alternative code, chapter, category, description, status of operation,
  sex (absolute and scrutiny), method of delivery, OPCS version, and whether the code is only a
  secondary code, only for females or males, or mainly for females or males (as `is_…`
  booleans). A code without a chapter or category takes its 3-character parent's.
