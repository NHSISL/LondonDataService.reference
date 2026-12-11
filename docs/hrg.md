# HRG trim points

The hand-written model `hrg__trim_point` (table `hrg.trim_point`,
[names](design.md#names-in-snowflake)) rebuilds ETL01's `dbo.HRGTrimPoint` (its
`Publish.dbo_HRGTrimPoint` procedure): for each HRG, tariff type and financial year, the long-stay
trim point in days for elective and non-elective stays, one row each. It is keyed by HRG code and
tariff type code instead of ETL01's surrogate keys.

| ETL01 reads | UKHFD | Here |
|---|---|---|
| `SCD.HRG4_TrimPoint`, loaded by `ETL._Custom_HRG4` from `Staged.HRG4_APCandOPROC` | `PbR.APC_and_OPROC` | Source (`model: false`) |
| `UKHD_PbR_v2.Maternity_Prices_Mapping_HRGs_To_6_Payment_Levels` and `Maternity_Prices_Delivery_Phase_6_Level` | The same | Sources |
| `Dictionary.dbo.HRG` (surrogate keys) | `PbR.All_HRGs_SCD` | Not needed: keyed by HRG code |
| `Dictionary.dbo.SUSTariffTypes` (surrogate keys) | None: ETL01's own list | Not needed: the tariff type code |

Only `PbR.APC_and_OPROC` has the columns the trim points need (`PbR_Type`, `Road_Test`,
`Effective_From` and the two trim point columns; refresh of 2026-12-06), so it is the one used.
`PbR_v2.APC_and_OPROC` stays configured as a source; whether its later years should be added is
open question Q25.

| Column | From |
|---|---|
| `hrg_code` | `HRG_Code`, or the maternity mapping's `HRG` |
| `tariff_type` | `PBR`; for 2015-16, `DTR` (`PbR_Type` `Standard`), `ETO` (`ETO`) or `UNK` (any other); maternity trim points take var `lds_reference_hrg_maternity_tariff_type` |
| `financial_year` | `2019-20`: the year of `Effective_From`, or for maternity trim points read from the file's name |
| `is_elective_stay` | Whether it is the elective trim point (else non-elective) |
| `trim_point_days` | The trim point; a missing one gives no row |
| `is_from_maternity_prices` | Whether it is a maternity delivery phase trim point |

## ETL01's rules, kept

- For each effective date and `PbR_Type`, only the rows with the lowest `Road_Test` are used. A
  row without a road test is not used (as ETL01's join).
- The financial year is the year of the row's `Effective_From` (`2015` gives `2015-16`).
- Maternity trim points come from each file's payment levels: each HRG takes the trim points of
  its payment level in the same file.

## Financial years of maternity files

The maternity tables have no dates: each row has only its file's name, such as
`20230320100000\20230320100000_23-25SYN_Annex-23-24-prices.xlsx` (made up, in the form of the real
ones), and the names follow no one pattern. The financial year is the first of these in the name,
tried in this order:

| Written | Read as |
|---|---|
| `2021-22` or `2021_22` | 2021-22 |
| `21-22` or `21_22` | 2021-22 |
| `2122` (`1920`, `2021`) | 2021-22 (2019-20, 2020-21) |

A match must not be part of a longer run of digits (so timestamps and reference numbers such as
`PRN01234` never match), and its second year must follow its first (so `23-25`, the two-year 2023-25
payment scheme, does not match, and the `23-24` later in that name does). A name with no year
(`Planning_workbook`) takes the first financial year after the date of the timestamp it starts with,
since files are published before the year they are for (`20181211...` gives 2019-20); a name that
starts with no real timestamp (`00000000001234`) and has no year gives a null year, and its test
warns.

Several files can be for one year (consultations, revisions, pay awards): only the one published
last is used, by the timestamp its name starts with. A name without a real timestamp comes after
those with one; ties go to the one UKHFD loaded last (`Created_Date`). Over the 29 files UKHFD held
in December 2026 this keeps one file for each year from 2019-20 to 2026-27, each the year's last
revision or pay award (open question Q32).

## Differences from ETL01

- Maternity financial years are written `2019-20`, as the others; ETL01 wrote `2019/20` for them,
  read from the 7 characters after the name's first `_`, which for today's names is the
  timestamp's (so most rows had no year). Only the last file of each year is used; ETL01 used
  every file.
  `is_from_maternity_prices` tells them apart, so an HRG with both kinds in one year has two rows.
- ETL01 gave maternity trim points its tariff type surrogate key 2, from its own list, which is
  not in UKHFD: var `lds_reference_hrg_maternity_tariff_type` (`PBR`,
  [placeholders](placeholders.md)) gives their tariff type code.
