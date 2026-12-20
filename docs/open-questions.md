# Open questions

Decisions still to make about existing features. Until one is made, the current behaviour stands
and is put behind configuration where it can be. When an item is decided, move it to "Resolved"
with the outcome. New or better functionality is in [feature-improvements.md](feature-improvements.md).

| ID | Question | Current behaviour |
|---|---|---|
| Q1 | Should models keep `unique_column` (UKHD's built key), or only the columns it is built from? | Kept, and tested unique; `config.meta.business_key_built_from` lists its parts |
| Q2 | Materialisation in each environment: tables, views or secure views (for consumers in other accounts)? | Tables |
| Q4 | How to present the 31 UKHD tables without SCD columns (pass-through with snake_case names?), including geometry columns | Not presented ([migration.md](migration.md)) |
| Q15 | Hand-crafted links in the organisation tree (links ODS doesn't have), say a seed `organisation__edge` would add like hosting | Not built: a second step |
| Q17 | A link wholly outside a path's period leaves the period as it was (as ETL01): such a path is reported for a period when it didn't hold. Keep for parity, or drop such paths? | Kept, as ETL01 (owner, Dec 2026: keep for now; still open) |
| Q18 | ETL01's organisations came from `Dictionary_SCD.dbo.Organisation`. Does it hold organisations beyond ODS (hand-added, non-ODS), or primary roles chosen differently? | Organisations from `ODS_API.Organisation_SCD`; primary role from `ODS_API.Role` |
| Q6 | Licence: AGPL-3.0 for now. Decide before accepting outside contributions (relicensing later needs every contributor's consent, or a CLA) | AGPL-3.0 |
| Q8 | Tables with `Licence_Even_More_Care_Reqd`: refuse them unless a setting confirms the licence was reviewed? | Presented, with `config.meta.is_licence_even_more_care_required` |
| Q9 | Run CI on dbt v2 (the Apache-2.0 build of the Fusion engine) as well as dbt Core 1.x? | dbt Core 1.12 only |
| Q10 | Warn in CI when `Release_Details.Column_Changes` shows a change to a column we present | Not built |
| Q11 | Should the models also rebuild on a schedule, or when UKHFD publishes a release (Snowflake task, scheduled pipeline run, orchestrator)? | Built on change only: Azure Pipelines runs `scripts/deploy.sh` on merge to `main` (test) and on release tags (uat, prod) ([environments.md](environments.md)) |
| Q12 | Should `DMPlusD` (snake_case `dm_plus_d`) and other schemas get `schema_aliases`? | snake_case of the schema |
| Q13 | Map each ETL01 Dictionary output table to its new model, for consumers moving over | Base tables mapped in `config/etl01_dictionary.yml` ([migration.md](migration.md#etl01s-dictionary-tables)); ETL01's views not listed yet |
| Q14 | For each of the 10 discontinued tables ETL01 reads that are still undecided ([migration.md](migration.md)): keep it frozen (`is_kept_on_discontinue: true`), move consumers to UKHFD's suggested replacement, or drop it? | Commented out of `config/ukhd.yml`, so not presented |
| Q20 | Separate test and UAT Snowflake accounts (being requested), and until then the service users, roles and Azure DevOps names for the interim test and UAT databases in the development account | Interim: test and UAT are `_TEST` and `_UAT` databases in the development account, each with its own warehouse and roles ([environments.md](environments.md#accounts)); pipeline names are `TBC_` placeholders |
| Q21 | ETL01's SNOMED transitive closure has extra rows: the root (138875005) with super type -1, and each top-level concept with itself ([snomed.md](snomed.md#the-transitive-closure)). Keep them, or present only the closure? | Kept, for parity: var `lds_reference_snomed_closure_etl01_rows` (true) |
| Q23 | ETL01 gave an AMP its VMP's BNF code (the VMP to BNF and ATC map), not its own (the AMP to BNF map, which ETL01 used for AMPPs). Keep, or use the AMP's own? | Its VMP's, as ETL01 ([dm-plus-d.md](dm-plus-d.md#bnf-codes)) |
| Q24 | ETL01 took BNF chapter names, web links and `IsOfficialBNF` from a NICE chapter list (`Staged.BNF_NICE_Chapters`, a local file). Still wanted? If so, as a seed | Left out: names from NHSBSA's codes ([bnf.md](bnf.md)) |
| Q25 | HRG trim points: only `PbR.APC_and_OPROC` has the columns they need (`PbR_Type`, `Road_Test`, `Effective_From`, the trim points; refresh of 2026-12-06), so it fed ETL01's `Staged.HRG4_APCandOPROC`. Should the years only `PbR_v2.APC_and_OPROC` has be added, and if so, how are its trim points and years read? | From `PbR.APC_and_OPROC` only ([hrg.md](hrg.md)) |
| Q26 | ETL01's `dbo.ElectoralWard` came from `ODS.Ward_Health_Matrix_SCD`, not published since 2017 (UKHFD points to `ONS_Codes`). Still wanted? If so, from which `ONS_Codes` table? | Not rebuilt; each postcode has its current ward ([postcode.md](postcode.md)) |
| Q27 | Is every `Read_Codes` table configured? The 13 configured all exist (refresh of 2026-12-06), but the exports seen are cut at 1,000 rows, so the list may miss some. Check with `select Table_Name from Release_Details.All_Available_Tables where Table_Schema = 'Read_Codes'` | 13 configured ([read-codes.md](read-codes.md)); a wrong name stops `refresh` |
| Q28 | OPCS-4: build `dbo.Procedure` from `Codes_And_Titles`, `Meta_Data` and `OPCS4_Chapter` (as ETL01), or from `OPCS4.Codes_With_Chapters_And_SubChapters_SCD`? That table is only at 3-character level, so it can't replace the others | The three ETL01 tables, with each code's chapter and subchapter from `Codes_With_Chapters_And_SubChapters_SCD` (its overflow codes, [icd10-opcs4.md](icd10-opcs4.md#chapters)) |
| Q29 | Re-casing chosen UKHFD columns. Snowflake compares text with case (ETL01's SQL Server did not), and ODS spells some values in either case (`predecessor`, [organisation.md](organisation.md)). Proposal: a per-table `column_case` setting in `config/ukhd.yml` listing only the columns to re-case, each `upper`, `lower` or `proper` (for example `column_case: { Status: upper }`); every other column as delivered. The generator would refuse unknown and business-key columns. `proper` would need its own macro (DuckDB has no `initcap`) and mangles acronyms (`NHS` to `Nhs`), so ETL01's organisation-name cleaning would be a separate display column once its rule is known. It would not reach the hand-written models that read UKHFD tables directly (the organisation models, `ecds_etos__code_set`). Fixed-list values compared in hand-written models (ODS `Status`, `Rel_Status`, `DateType`) could instead be mapped to one spelling there, with tests listing their values | Not built: each column as delivered; only `organisation__successor.successor_type` is mapped to one spelling |
| Q30 | OPCS-4: ETL01's `dbo.Procedure` had five flags (only a secondary code; only for females, only for males; mainly for females, mainly for males). Which `OPCS4.Meta_Data` values give each? | Left out; `status_of_operation`, `sex_absolute`, `sex_scrutiny` and `selection_indicators` as UKHFD gives them ([icd10-opcs4.md](icd10-opcs4.md#differences-from-etl01)) |
| Q31 | ICD-10 and OPCS-4: UKHFD holds each code once per version of the classification. One row per code (as ETL01's tables, chosen by loaders not seen), or every version? | One row per code: its latest `Effective_From`, then version ([icd10-opcs4.md](icd10-opcs4.md#one-row-per-code)) |
| Q32 | HRG maternity trim points: several price files are for one financial year (consultations, revisions, pay awards). Use only the last published (by the timestamp in its name), or keep each file's trim points with the file named? | The last published ([hrg.md](hrg.md#financial-years-of-maternity-files)) |
| Q33 | Which of the remaining dataset families in `config/etl01_dictionary.yml` are active: `ae_cds`, `ecds`, `ers`, `primary_care`, `prescribing`, `pds`, `cqc`, `geography`, `calendar`? (`sus`, `mhsds` and `units` are active; `mhldds`, `commissioning` and `finance_activity` are not.) Also: is each table's `used_by` right? | `is_active: null`; their 31 tables with no model are not built ([migration.md](migration.md#etl01s-dictionary-tables)) |
| Q34 | lds.datapoints reads `reference.practice_icb` and `reference.lsoa_icb`. ETL01's attribution tables were for the 2020/21 merges, so not rebuilt. Build them from current data instead: practice to ICB from ODS relationships (`organisation__relationship`), LSOA to sub-ICB and ICB from ONS's lookup? With what history (effective dates)? | Not built |
| Q35 | Local groupings, each on its own: `dbo.Age`, `AgeBand`, `AgeBand_GP` (age bands; a seed keyed by band code?), `AgeBand_StandardPopulation` (standard population weights, published data: a seed?), `CostBand`, `Staff` (names local staff: personal data, so recommended not required in a public repository) | Not built; `local_groupings` is `is_active: null` |
| Q36 | Units: UCUM is required. Are ETL01's own unit tables (`dbo.Unit`, `UnitAlternativeSymbol`, `UnitConversion`, `UnitMapping`, which map local labels and conversions to units) also wanted, or does UCUM replace them? Where does UCUM come from (UKHFD doesn't list it in the tables configured so far)? | Not built; all seven are required in the map |
| Q37 | MHSDS is active. Are the mental health care cluster tables (`MH.PbrCareCluster`, `EndReason`, `Review`, `ReviewPeriod`, `SuperClass`) still wanted? Clusters were withdrawn nationally, but older MHSDS data carries them | Required in the map, as `mhsds` |

## Resolved

| Decision |
|---|
| ETL01 Dictionary tables (Dec 2026): no surrogate keys in the new build; a table is rebuilt only if an active dataset relies on it. Active: SUS (APC and OP), MHSDS, UCUM. Not active: MHLDDS; commissioner attribution (it was for the 2020/21 CCG to ICB merges); F&A and SLAM. Local groupings are reviewed table by table (Q35). Recorded in `config/etl01_dictionary.yml` |
| The service and repository are the reference service, `lds.reference` (formerly "Dictionary"); source-agnostic, as it may hold reference data from other sources. |
| Only configured tables get models; the starting list is the SCD tables ETL01 reads. |
| Each configured table gets a current (SCD1) model; `history: true` adds a separate `__history` model, so no setting changes a model's grain. |
| Column names are snake_case. Added columns: `is_in_source`, `effective_from`; history adds `effective_to` and `is_latest`. `Import_Date`, `Created_Date` and UKHD's `Effective_To` are not presented. |
| Open period ends are filled with fixed dates by default (configurable, or null) so temporal joins are simple. |
| Every model has its own YAML documenting its columns, including how effective and validity periods differ. |
| `ODS_API` objects need a custom approach beside the generator. |
| Q5: `ODS_API.Concept_SCD` and `Organisation_SCD` (SCD tables) get generated models; the other nine `ODS_API` objects are sources only (`model: false`), the base for hand-written models (owner). |
| The hosted provider list and ETL01's `Meta.OrganisationRelationshipMapping` are public information, kept as seeds in `seeds/lookups/` (owner). |
| Surrogate keys (`SK_*`) are not carried over from ETL01: models use ODS codes and other business keys only (owner). |
| The organisation tree's rules are a seed (`lookups__organisation_tree_rule`), not code (owner). |
| A table UKHFD discontinues is refused unless its entry sets `is_kept_on_discontinue: true`, a deliberate per-table choice. |
| Q7: publishing UKHFD's list of tables and columns here (in `metadata/ukhd.json` and the generated models) is non-sensitive (owner). |
| UKHFD names are mixed case (quoted), and share objects carry a `dim_` prefix. |
| No UKHD business key has more than two columns. |
| Q3: one Snowflake account per environment (dev, test, uat, prod) with the database named the same in each (`LDS_REFERENCE_DATABASE`). Every target, dev included, uses plain schema names (`ukhd`); each engineer has their own database, cloned in the development account (`<database>_<initials>`). Prefixed dev schemas (`dbt_<user>_ukhd`) are an opt-in for engineers sharing a database ([environments.md](environments.md)). |
| Deployment is by Azure Pipelines first (`azure-pipelines.yml` running `scripts/deploy.sh`), GitHub Actions later. Pull requests never reach Snowflake. |
| `ODS.SHAs_ITClusters_GORs_SCD` is not presented: UKHD flags several latest rows for 26 codes (113 rows, within as well as across its feeds; seen Dec 2026), and SHAs, IT clusters and GORs are obsolete. |
| Q16: the final successor follows the succession chain to its end, recursively (`organisation__successor`), not ETL01's immediate successor (owner). |
| Q19: parity. On Snowflake, `organisation__dissemination_descendent` has as many rows as ETL01's `OrganisationDisseminationDescendent` view: 46,275 in all, and the same count for each anchor (owner, Dec 2026; counts compared, not row by row). |
| Each UKHD schema is built in a schema of its own, `ukhd__<schema>`, and tables are named without their schema (`ukhd__data_dictionary.treatment_function_code`, `organisation.edge`, `lookups.hosted_provider`); dbt model names keep the prefix (owner). |
| Q14, in part: `SNOMED.Ref_Set_Complex_Map_SCD` is kept, frozen (`is_kept_on_discontinue: true`), as ETL01 presented it (owner, Dec 2026). |
| Q4, in part: geometry columns (boundaries and centroid points) are not presented in Snowflake (owner, Dec 2026). |
| MSOA names come from UKHFD's `MSOA_Names.House_Of_Commons_Library_MSOA_Names_v3_SCD` (the current version; v1 and v2 are discontinued) (owner, Dec 2026). |
| Q22: ETL01's ECDS_ETOS tables are rebuilt from `ECDS_TOS.Code_Sets` (a table per sheet of the latest file), and `dbo.OutputArea` from 18 `Ordnance_Survey` tables with the House of Commons Library's MSOA names, without geometry, parent links or Townsend scores, which ETL01's procedure didn't fill (owner, Dec 2026). |
| SNOMED rows UKHD no longer loads: the transitive closure, description types and the choice of a description's language reference set, a concept's preferred term and a metadata name use only rows still in the source (`is_in_source`); every row stays in the tables that present them (owner, Dec 2026). |
| A concept's preferred term (`snomed__concept`) is taken as ETL01 took it: from a description whose chosen language membership is preferred, whether or not that membership is active or still loaded (owner, Dec 2026). |
