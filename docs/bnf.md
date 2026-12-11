# BNF hierarchy

The hand-written models in `models/bnf/` rebuild ETL01's `dbo.BNF_Chapter` and
`dbo.BNF_Substance_Product_Presentation` (from its `ETL._Custom_BNF_*` and `Publish.dbo_BNF_*`
procedures) in schema `bnf` ([names](design.md#names-in-snowflake)), from NHSBSA's BNF codes in
UKHFD, `BNF.BNF_Code_Information_SCD` (generated model `bnf__bnf_code_information`; ETL01 read the
same data as `SCD.BNF_NHS-BSA_Codes`).

| Model | Table | One row per |
|---|---|---|
| `bnf__chapter` | `bnf.chapter` | Chapter (2 characters), section (4), paragraph (6), subparagraph (7) |
| `bnf__substance_product_presentation` | `bnf.substance_product_presentation` | Chemical substance (9), product (11), presentation (15) |

Each row of `BNF_Code_Information_SCD` is a presentation in one BNF version, with the codes and
names of every level above it. Each level's codes are taken from it, with the rules ETL01 used:

- A section or paragraph code ending `00`, a subparagraph code ending `0`, and a substance or
  product code ending `00` stand for "no such level" and are left out. So are codes named
  `DUMMY ...`.
- A code's name is the one most of its rows give, then the latest, then the first
  alphabetically (ETL01 took the most common, ties unresolved), with runs of spaces made one
  (ETL01's `RemoveExcessWhitespace`, for substances, products and presentations; here for all).
- `chapter_path` and `path` join the names from the top with ` > `. A product whose substance is
  left out, or a presentation whose product is, starts its own path, as in ETL01.
- A presentation's `chapter_code` is the subparagraph its code starts with, else the paragraph,
  section or chapter (ETL01's `SK_BNFChapterID`).
- A generic presentation has `AA` as characters 10 and 11. A branded presentation's
  `generic_equivalent_code` is the first generic one with the same substance and, as its
  strength and formulation, the branded one's last two characters.

As ETL01, codes no longer in UKHFD's latest load are kept; `is_in_source` says which they are.

DM+D products link to subparagraphs by `bnf_subparagraph_code` ([dm-plus-d.md](dm-plus-d.md)).

## Differences from ETL01

- NICE's chapter list (`Staged.BNF_NICE_Chapters`: official names, links to the BNF web pages and
  `IsOfficialBNF`) is not in UKHFD, so it is left out; ETL01 preferred its names to NHSBSA's
  (open question Q24). `chapter_number` is made from the code.
- ETL01's `SK_BNFParentID` pointed at a product, substance or chapter; here `parent_code` is the
  product or substance, and `chapter_code` the chapter level.
- The generic equivalent is only looked for for presentations (ETL01 also matched product and
  substance codes against the pattern, which can't find a real equivalent).
- A path is made of the levels that exist (ETL01's was null where a level between was left out).
- ETL01's `BNF_National_ePACT_Codes` (from a local file) is not rebuilt; ETL01 published no table
  from it.
- Keyed by codes; surrogate keys and dates created and updated are not carried over.
