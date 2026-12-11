# Read codes

The hand-written model in `models/read_codes/` rebuilds ETL01's `dbo.ReadCodes` (its
`ETL._Custom_ReadCodes` and `Publish.dbo_ReadCodes` procedures) in schema `read_codes`
([names](design.md#names-in-snowflake)), from UKHFD's `Read_Codes` tables.

| Model | Table | One row per |
|---|---|---|
| `read_codes__read_code` | `read_codes.read_code` | Read v2 or CTV3 code |

Every table UKHFD's `Read_Codes` schema holds (as far as the exports seen name them) is in
`config/ukhd.yml`, so each also has a generated model in `ukhd__read_codes`
([open question Q27](open-questions.md)). The model reads five of them:

| Generated model | UKHFD table | Used for |
|---|---|---|
| `read_codes__cv2` | `CV2_SCD` | Read v2 codes and their preferred terms |
| `read_codes__cv2_bnf_map` | `CV2_BNF_Map_SCD` | The BNF chapter of a Read v2 code |
| `read_codes__cv3_description` | `CV3_Description_SCD` | CTV3 codes: their preferred (`Desc_Type` `P`) term ids |
| `read_codes__cv3_terms` | `CV3_Terms_SCD` | CTV3 terms |
| `read_codes__cv3_hierarchy` | `CV3_Hierarchy_SCD` | CTV3 parents |

## Rules

- A code is shown without its trailing dots (`A1` for `A1...`), as ETL01; `read_code_alt` keeps
  the 5-character form.
- CTV3 codes are those with a preferred description still in the source. The term is the
  198-character term, else the 60-, else the 30-character one, of the lowest term id if there
  are several.
- Read v2 codes are every row of `CV2_SCD`, still in the source or not (ETL01 kept codes no
  longer published; `is_in_source` says which they are). A code in both is one row, with Read
  v2's term.
- The BNF chapter: Read v2's BNF map gives `04.07.01.01`, which is subparagraph `0407011` of
  `bnf__chapter` ([bnf.md](bnf.md)); `04.07.00.00` gives section `0407`, and so on (ETL01's
  `SK_BNFChapterID`).
- The parent: for a code in the CTV3 hierarchy, one of its parents (rows still in the source)
  that is a code here: the latest, then the first in `List_Order`, then the code without its last
  character, then the lowest. For any other code, the code without its last character, where that
  is a code here (ETL01's rule for Read v2).
- `read_v2_parent_read_code`: for a Read v2 code, the code without its last character, where that
  is a Read v2 code. `ctv3_parent_read_code`: for a CTV3 code, the first of its hierarchy parents,
  in the order above, that is a CTV3 code. A code in both terminologies can have different parents
  in each.

## Differences from ETL01

- ETL01 read the CTV3 hierarchy from `Staged.ReadCode_CTV3_Hierarchy`, a copy it loaded from
  `UKHD_Read_Codes.CV3_Hierarchy_SCD`. This model reads `CV3_Hierarchy_SCD` itself.
- ETL01 ranked a code's parents by UKHD's `Created_Date` first; the generated models drop that
  column, so the latest is by `effective_from` here. The rest of the order is ETL01's.
- Keyed by code; surrogate keys (`SK_ReadCodeID`, `SK_BNFChapterID`, `SK_ParentID`) and dates
  created and updated are not carried over.
