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
  its payment level in the same file. The financial year is the 7 characters after the file
  name's first `_`, read as `2019-20` (or `2019_20`), `19-20` (or `19_20`) or `1920`; a name
  matching none gives a null year, and its test warns.

## Differences from ETL01

- Maternity financial years are written `2019-20`, as the others; ETL01 wrote `2019/20` for them.
  `is_from_maternity_prices` tells them apart, so an HRG with both kinds in one year has two rows.
- ETL01 gave maternity trim points its tariff type surrogate key 2, from its own list, which is
  not in UKHFD: var `lds_reference_hrg_maternity_tariff_type` (`PBR`,
  [placeholders](placeholders.md)) gives their tariff type code.
