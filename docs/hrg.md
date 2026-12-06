# HRG trim points (to build)

ETL01's `Publish.dbo_HRGTrimPoint` builds `dbo.HRGTrimPoint`: for each HRG, tariff type and
financial year, the trim point in days for elective and non-elective stays (one row each). Its
sources:

| ETL01 reads | UKHFD | Here |
|---|---|---|
| `SCD.HRG4_TrimPoint`, loaded by `ETL._Custom_HRG4` from `Staged.HRG4_APCandOPROC` | `PbR.APC_and_OPROC` or `PbR_v2.APC_and_OPROC` (ETL01 reads both; which fed the trim points is to confirm) | Both configured as sources (`model: false`) |
| `UKHD_PbR_v2.Maternity_Prices_Mapping_HRGs_To_6_Payment_Levels` and `Maternity_Prices_Delivery_Phase_6_Level` | The same | Configured as sources |
| `Dictionary.dbo.HRG` (surrogate keys) | `PbR.All_HRGs_SCD` | Not needed: keyed by HRG code |
| `Dictionary.dbo.SUSTariffTypes` (surrogate keys) | None: ETL01's own list | Not needed: the tariff type code (`PBR`, `DTR`, `ETO`) |

These tables have no SCD columns, so they await a refresh (`lds-reference refresh`) to put their
columns in `metadata/ukhd.json`; the model is written against them once they are there.

ETL01's rules, to keep:

- The financial year is the year of the row's `Effective_From` (`2015` gives `2015-16`).
- The tariff type is `PBR`, except for 2015-16, when it is `DTR` for `PbR_Type` `Standard` and
  `ETO` for `ETO`.
- For each effective date and `PbR_Type`, only the rows with the lowest `Road_Test` are used.
- Maternity trim points come from each file's payment levels (one row per HRG, level and file),
  the financial year from the file name; ETL01 gave them the tariff type of its surrogate key 2.
