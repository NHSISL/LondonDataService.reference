# Changelog

## Unreleased

### Added
- `organisation__practice`: one row per practice (prescribing cost centres in England and Wales,
  GP practices in Scotland and Northern Ireland) with its status, including dormant from ODS's
  practice files, roles, address, 2021 output areas, primary care network, commissioner (and its
  current successor), authority and region. Replaces ETL01's `dbo.OrganisationMatrixPractice`,
  `dbo.PracticeMatrix` and `dbo.OrganisationHierarchyPractice` (160 built, 29 required left).
  New seeds `lookups__practice_role` and `lookups__organisation_status`; the relationship mapping
  gains type N (primary care network), which `organisation__grouping` returns, and rows for
  practices in Wales (local health board, and region), Scotland (health board) and Northern
  Ireland (local commissioning group); open points in Q44. Status reads both forms of ODS's
  practice files: ACTIVE, INACTIVE and DORMANT in current rows, A, C, D and P in legacy rows.

### Changed
- Data Dictionary code lists are presented in one shape: `code`, `description`,
  `short_description`, `category`, `notes`, `valid_from`, `valid_to`, in that order (with
  `is_in_source` and the period columns last). `code` (UKHFD's `Main_Code_Text`) is the business key in place of
  `unique_column`; `attr_name`, `unique_column` and the code-part and sub-description columns,
  empty in all 244 code lists, are left out, and blank text is null. New `schema_layouts`
  setting in `config/ukhd.yml`, with `column_order` (docs/configuration.md). The source of each code list gets the new
  `columns_are_empty` test, as a warning, on the columns left out for being empty. **Breaking**
  for anything reading the old column names of `data_dictionary__*` models; nothing in the LDS
  repositories does.
- GitHub Actions moved off the deprecated Node.js 20 runtime, each pinned to a commit with its
  version in a comment: checkout v7.0.1, setup-python v7.1.0, upload-pages-artifact v5.0.1,
  deploy-pages v5.0.1 (#20). Dependabot offers updates to them weekly (`.github/dependabot.yml`),
  and checkout no longer keeps the job's token in `.git/config`.
- The dbt docs site is built with dbt v2 (a pinned release), without a warehouse; the classic
  dbt Core site is the `docs-v1` workflow, run by hand to go back (docs/dbt-docs.md). The
  `docs-v2-trial` workflow is removed. Column types come from the integration tests' DuckDB build,
  written into the build's copy of the YAML by the new `lds-reference docs-types`.

### Added
- Models for the 233 UKHFD `Data_Dictionary` tables that hold the codes of the coded elements in
  `config/data_dictionary_elements.yml` (`data_dictionary__<table>`, one row per code; 244 such
  models in all), from refreshed metadata. ETL01 tables that decode those elements now name the
  models that replace them (157 built, 32 required with no model). MSDS and CSDS are active.
  UKHFD's table renames settle Q42 (admission and discharge method, discharge destination,
  accommodation type, consultation mechanism).
- `outputs` in `config/data_dictionary_elements.yml`: the output schemas (SUS APC and OP,
  MHSDS, MSDS, CSDS, as NECS publishes them) with a column the element describes, from the
  store's extended properties. 48 coded elements found only in the outputs (older names, retired
  elements, CDS header fields) are added, 321 in all; ETL01 tables that decode them name them
  (Q37, Q38, Q41 updated; Q43 new). `docs/data-dictionary-elements.md` lists them.
- The coded data elements of MHSDS, MSDS and CSDS (218, from the NHS Data Dictionary, Dec 2026)
  join `config/data_dictionary_elements.yml` (273 in all, 213 UKHFD tables), listed in
  `docs/data-dictionary-elements.md`. ETL01's `MH.*` tables name the MHSDS elements they decode;
  new `msds` and `csds` families (`is_active: null`, Q33). Elements whose UKHFD table is
  discontinued carry a `note` (Q42); `MH.*` tables with no current element are Q41.
- `config/data_dictionary_elements.yml`: the 77 coded CDS v6-3 data elements, each to be presented
  from the UKHFD `Data_Dictionary` table that holds its codes, matched by its Data Dictionary page:
  75 have one (71 tables, 8 configured so far); 44 are new to the service.
- `config/etl01_dictionary.yml`: each of the 288 base tables of ETL01's Dictionary database, with
  the model that replaces it, why it is not required, or the dataset families that would require it
  (113 built, 76 required with no model yet, 32 undecided, 67 not required), with the CDS v6-3
  data elements behind the SUS tables (`data_elements`); `docs/cds-v6-3.md` lists the 83 coded
  CDS v6-3 elements, their formats and code counts, and the tables that decode them. SUS, MHSDS and UCUM
  are active; MHLDDS, commissioner attribution, F&A and SLAM are not. A test checks the map, the
  lists in docs/migration.md, and that no model has a surrogate key (`sk_`) column (F1).
- Column types in the dbt docs site, from the integration tests' DuckDB build (DuckDB's names for
  them): `lds-reference docs-catalog` and `scripts/build-docs.sh --types-from` (docs/dbt-docs.md).
- The `docs-v2-trial` workflow: builds the docs site with dbt v2 (Fusion), without a warehouse, as
  a run artifact; never deployed (docs/dbt-docs.md#trying-dbt-v2).
- The dbt docs site, published to GitHub Pages from `main` by the `docs` workflow and built by
  `scripts/build-docs.sh` without a Snowflake connection (docs/dbt-docs.md).
- `docs/feature-improvements.md`: functionality to add or improve, kept apart from open questions
  about existing features. F1, cover every ETL01 Dictionary product; F2, reference products next to
  the datasets that use them (secure views made by the engine over a published catalogue).
- `snomed_reporting_model__sct_query_closure`, a view: the SNOMED transitive closure and NHS
  Digital's Query Table together, so a filter on one concept finds its active and inactive
  descendants, or runs a code list written with an inactive concept, with every Query Table row
  and provenance kept (docs/snomed.md#finding-inactive-descendants). The docs explain the
  Query Table's pairs of active concepts that the closure doesn't hold: almost all provenance 2 or 3.
- HRG trim points (`models/hrg/`, schema `hrg`): `hrg__trim_point`, as ETL01's `dbo.HRGTrimPoint`,
  from `PbR.APC_and_OPROC` (the only one with the columns it needs: Q25) and the maternity prices
  (docs/hrg.md). Var `lds_reference_hrg_maternity_tariff_type`. A maternity file's financial year
  is found anywhere in its name (`2021-22`, `21-22`, `2122`), else from its timestamp, and only the
  last file of each year is used (Q32).
- ICD-10 and OPCS-4 code lists (`models/icd10/`, `models/opcs4/`): `icd10__diagnosis` and
  `opcs4__procedure`, as ETL01's `dbo.Diagnosis` and `dbo.Procedure`, one row per code (Q31),
  without ETL01's five OPCS-4 flags (Q30) (docs/icd10-opcs4.md). OPCS-4 chapters and subchapters
  come from source `OPCS4.Codes_With_Chapters_And_SubChapters_SCD`, so overflow codes (`O01`) are
  in their real chapters. Text versions are ordered as numbers (`4.10` after `4.9`), and a blank
  ICD-10 modifier counts as none.
- `postcode__pseudo_postcode`: every pseudo postcode in UKHFD's three lists, and a test that warns
  if the postcode rule gives one they lack (docs/postcode.md#pseudo-postcodes).
- Read code model (`models/read_codes/`, schema `read_codes`): Read v2 and CTV3 codes with their
  terms, BNF chapters and parents, as ETL01's `dbo.ReadCodes`, with the CTV3 hierarchy read from
  UKHFD's `Read_Codes.CV3_Hierarchy_SCD` instead of ETL01's staged copy (docs/read-codes.md). All
  13 `Read_Codes` tables the exports name are configured (Q27).
- SNOMED models (`models/snomed/`, schema `snomed`): concepts with preferred terms, descriptions
  with their language reference set, every SNOMED id, and module, definition status and
  description type names, as ETL01's `Snomed.*` and `Meta.Snomed*` tables
  (docs/snomed.md#etl01s-snomed-tables). Sources `SNOMED.Stated_Relationship_SCD` and
  `Text_Definition_SCD`.
- Postcode models (`models/postcode/`, schema `postcode`): postcodes with their geography and
  pseudo postcode, and districts and sectors, as ETL01's `dbo.Postcode` and `dbo.PartialPostcode`
  (docs/postcode.md). Generated models for UKHFD's three pseudo postcode lists (the two
  Commissioner Assignment Method lists keyed by `Country`: several countries share a pseudo
  postcode).
- Metadata refreshed (2026-12-06): the 13 `Read_Codes` tables, the pseudo postcode lists and the
  ICD-10, OPCS-4 and PbR sources all exist; their placeholder rows are removed.
- Sources for ICD-10 and OPCS-4 (`model: false`), to build ETL01's `dbo.Diagnosis` and
  `dbo.Procedure` after a refresh (docs/icd10-opcs4.md). `Publish.cqc_Location` is the generated
  `ukhd__cqc.locations` (docs/migration.md). Open questions Q26 to Q28.
- DM+D product models (`models/dm_plus_d/`, schema `dm_plus_d`): virtual and actual medicinal
  products and packs with their codes described and their BNF codes, as ETL01's `DM+D.*` product
  tables, keyed by DM+D identifiers (docs/dm-plus-d.md).
- BNF hierarchy models (`models/bnf/`, schema `bnf`): chapters to subparagraphs, and chemical
  substances, products and presentations with paths and generic equivalents, from NHSBSA's BNF
  codes, as ETL01's `dbo.BNF_Chapter` and `dbo.BNF_Substance_Product_Presentation` (docs/bnf.md).
- Sources for the HRG trim points (`PbR.APC_and_OPROC`, `PbR_v2.APC_and_OPROC` and the two
  maternity price tables, `model: false`), to build ETL01's `dbo.HRGTrimPoint` after a refresh
  (docs/hrg.md). Open questions Q23 to Q25.
- e-Referral models (`models/e_referral/`, schema `e_referral`): the 24 code lists in UKHD's
  EBSX03 codified fields, one table each (ETL01's 22, and `SEX` and `ADVICEAUTHORISATIONTYPE`,
  which e-RS added since), and organisation roles, service clinic types and
  polling days split out of their `|`-separated lists, as ETL01's `E-Referral` tables
  ([docs/e-referral.md](docs/e-referral.md)). A test warns when e-RS adds a code list.
- NHS Digital's SNOMED CT reporting model (`models/snomed_reporting_model/`, schema
  `snomed_reporting_model`): concepts, descriptions with their UK description type, history,
  query table, language and simple reference sets, relationships and the IS-A transitive
  closure, as ETL01's `NHSD_SnomedReportingModel` ([docs/snomed.md](docs/snomed.md)). Vars
  `lds_reference_snomed_max_depth` and `lds_reference_snomed_closure_etl01_rows` (Q21).
- The integration tests build both over synthetic EBSX and SNOMED tables.
- `primary_care_domain__ref_set__history` (`ukhd__primary_care_domain.ref_set__history`): every
  version of the primary care domain reference set, for ETL01's first-active dates.
- ECDS Technical Output Specification models (`models/ecds_etos/`, schema `ecds_etos`): the
  latest specification's rows, and a table for each of the 28 sheets ETL01 presented
  ([docs/ecds-etos.md](docs/ecds-etos.md)). A test warns when the specification adds a sheet.
- `geography__output_area` (`geography.output_area`): census OAs, LSOAs and MSOAs for 2001, 2011
  and 2021 from 18 `Ordnance_Survey` tables, with the House of Commons Library's MSOA names, as
  ETL01's `dbo.OutputArea` without geometry ([docs/geography.md](docs/geography.md)).
- Sources for `ECDS_TOS.Code_Sets` and the `Ordnance_Survey` tables; generated models for the
  House of Commons Library MSOA names (v3) and `SNOMED.Ref_Set_Complex_Map_SCD`, kept though
  UKHFD discontinued it (Q14).

### Changed
- Open question Q29: a per-column setting to re-case chosen UKHFD columns.
- `docs/open-questions.md` records two decisions: SNOMED models use only rows still in the source
  where they choose between rows, and a concept's preferred term keeps ETL01's rule.
- **Every table moves.** Each UKHD schema is built in a schema of its own, `ukhd__<schema>`
  (config/ukhd.yml `output_schema`), not all in `ukhd`, and tables are named without their
  schema: `ukhd.data_dictionary__treatment_function_code` is now
  `ukhd__data_dictionary.treatment_function_code`, `organisation.organisation__edge` is
  `organisation.edge`, and `lookups.lookups__hosted_provider` is `lookups.hosted_provider`
  ([docs/design.md](docs/design.md#names-in-snowflake)). dbt model names, and so `ref()`, are
  unchanged. Drop the old `ukhd` schema and the old organisation and lookups tables from
  databases that have them.
- `check_environment` lists the schemas the build uses, and `deploy.sh --dry-run` lists the
  tables by the names the build gives them (`organisation.edge`), not the model names.
- `output_schema` must contain `{schema}` once and no other field: `ref_{database}_{schema}` or
  `ukhd__{{schema}}` (literal braces) is a configuration error, not a failure while generating.
- Schemas are named the same in every target, dev included (`ukhd`, `organisation`, `lookups`):
  each engineer builds in a database of their own, cloned in the development account
  ([docs/environments.md](docs/environments.md#engineers-own-databases)). Prefixed dev schemas
  (`dbt_<user>_ukhd`) are now an opt-in, `LDS_REFERENCE_PREFIX_SCHEMAS=true`, for engineers
  sharing a database. Deployed targets are never prefixed.

- Decisions: the final successor follows the whole succession chain (Q16); ETL01's path dates
  are kept for now (Q17, open). `organisation__dissemination_descendent` matches ETL01's view on
  Snowflake: 46,275 rows, and the same for each anchor (Q19). The `ODS_API` keys
  (`Organisation_SCD` on `OrgId_extension`, `Concept_SCD` on `id`) are confirmed by their unique
  tests on the share.

- `check_environment` also checks that the models' tables, if they exist, are owned by a role
  the target's role has (an account role, or a database role by its bare name): a clone keeps
  its owners, and dbt can't replace a table otherwise. A schema or a seed owned by another role
  is a warning, not a problem: the build needs grants on it the check can't see (`USAGE` and
  `CREATE TABLE`; `TRUNCATE` and `INSERT`). `docs/environments.md` says to clone only
  within the development account (a clone can't cross accounts) and how to take over a clone's
  tables.

### Removed
- `ods__sh_as_it_clusters_go_rs` (`ODS.SHAs_ITClusters_GORs_SCD`): UKHD flags several latest rows
  for 26 codes, so its unique test failed, and the organisations are obsolete. Drop its table
  from databases that have it.

### Fixed
- `organisation__successor.successor_type` kept ODS's spelling, and one ODS row has
  `predecessor` in lower case: the build failed its accepted values test, and a `successor` link
  in lower case would have been left out of the final-successor chain and the tree. The type is
  now always `Successor` or `Predecessor` (Snowflake compares text with case; ETL01's SQL Server
  did not).
- `read_codes__read_code` gains ETL01's two other parents: `read_v2_parent_read_code` and
  `ctv3_parent_read_code` (its `SK_ReadCodeParentID_ReadV2` and `_CTV3`), with synthetic codes
  whose parents differ in each terminology.
- `docs/read-codes.md` said ETL01 ranked a code's parents in no order; it used the same order as
  the model, by `Created_Date`. `docs/postcode.md` now describes
  `ODS.Postcode_Country_Pseudo_Codes_SCD` from its columns.
- `snomed__description`, `snomed__concept` and `snomed__metadata_concept` could choose a language
  membership, preferred term or name UKHD no longer loads, if its last version was active; they
  now prefer rows still in the source, as the transitive closure does.
- The integration tests enable only the five Read code models `read_codes__read_code` reads, so
  newly configured `Read_Codes` tables don't need synthetic data.
- `docs/postcode.md` listed the pseudo postcode rule's `ZZ99` case first; it is last, as in the
  model and ETL01.
- `sct_description.description_type` used language memberships UKHD no longer loads if their last
  version was active; it now uses only memberships still in the source.
- `effective_time` (`snomed_effective_time`) read a date from a file name not ending `.txt`; it is
  now null then, as documented.
- The SNOMED transitive closure left in an IS-A relationship UKHD no longer loads if its last
  version was active; it now uses only relationships still in the source (`is_in_source`).
- `lds_reference_snomed_max_depth` below 1 (or not a whole number) now stops the build with an
  error naming the setting, instead of a SQL syntax error from an empty closure. Tested in
  `tools/tests/test_snomed_macros.py`.
- `docs/open-questions.md` had lost its "Resolved" decisions in this branch; they are back,
  with the new decisions added below them. New test `tools/tests/test_docs.py` checks that every
  Markdown table row has as many cells as its header and that the earlier decisions stay on record.
- `organisation__edge` failed on Snowflake ("Unsupported subquery type cannot be evaluated"): the
  `keep_relationship_between_roles` rule used a subquery inside a correlated `not exists`, which
  DuckDB runs and Snowflake doesn't. The tree rules, the `ALT` code check in
  `organisation__descendent` and the anchor and provider checks in
  `organisation__dissemination_descendent` are now joins; results are unchanged (integration
  tests). A test keeps subqueries out of the hand-written models.
- Every model failed on Snowflake with `syntax error ... unexpected '{'`: the sources' database was
  the text `{{ env_var('LDS_REFERENCE_UKHFD_DATABASE', 'UKHFD') }}`. The var `ukhfd_database`
  held that call, and dbt puts a var's text into a source without rendering it again. The
  generated sources now read the variable themselves (var `ukhfd_database` if a project sets it,
  else env `LDS_REFERENCE_UKHFD_DATABASE`, else `UKHFD`), and a test checks the database dbt
  resolves. Run `lds-reference generate` to rewrite the sources. The integration tests didn't
  catch it because they set the var to a plain name.

## 0.1.0 (unreleased)

### Fixed
- `snomed__description`, `snomed__concept` and `snomed__metadata_concept` could choose a language
  membership, preferred term or name UKHD no longer loads, if its last version was active; they
  now prefer rows still in the source, as the transitive closure does.
- The integration tests enable only the five Read code models `read_codes__read_code` reads, so
  newly configured `Read_Codes` tables don't need synthetic data.
- `docs/postcode.md` listed the pseudo postcode rule's `ZZ99` case first; it is last, as in the
  model and ETL01.
- `check_environment` said a role lacked the `WRITER` database role when it had it: Snowflake's
  `IS_DATABASE_ROLE_IN_SESSION` answers FALSE for a qualified name (`DB.WRITER`) and needs the
  bare name, looked up in the current database.
- An empty `LDS_REFERENCE_DATABASE` (`LDS_REFERENCE_DATABASE=` in `.env`) was taken as a value,
  so dbt sent Snowflake `show objects in .<schema>` and failed with a syntax error at position 16.
  dbt now stops at once and says the variable is empty (`macros/generate_database_name.sql`).
- `lds-reference refresh` ignored a key-pair passphrase, so it couldn't use an encrypted key. It
  now reads `SNOWFLAKE_PRIVATE_KEY_PASSPHRASE`, as the dbt profile does; `.env.example` lists it
  (a test now checks `.env.example` lists every variable the code reads).
- The `dev` target's default schema (`dbt_<user>`) kept any `.`, `@` or `-` in the user name, so a
  user such as `first.last@example.org` got a schema name Snowflake can't create unquoted. Those
  characters are now `_`.
- Models read each table from the schema UKHFD keeps it in (`Underlying_Table_Schema`), not the
  schema it is configured under. Most `ODS` tables are in `ODS_Replica`, so 31 `ods__` models
  read objects that don't exist in `ODS`. Sources are now declared once per physical schema
  (`ukhd__ods_replica`, `ukhd__ods`).
- The integration tests built the project's own generated models (over the real share) as well
  as the synthetic ones, and failed once there were any. They now switch the package's models and
  sources off.
- On Windows, the first line of every generated file named `config\ukhd.yml` with a backslash,
  so files generated there differed from CI's and `generate --check` failed. It now uses `/`
  everywhere; run `lds-reference generate` again to rewrite them.
- On Windows, generated files and `metadata/ukhd.json` were written in the system encoding
  (cp1252), so dbt failed to read a description with a curly apostrophe. Every file is now read
  and written as UTF-8 with `\n` line endings. **Run `lds-reference refresh` again** to rewrite a
  snapshot made before this fix; `generate` rewrites model files written in the old encoding. Changes are listed with `/` on every platform.
- Generated YAML puts `meta` under `config`, as dbt 1.10 and later expect (no
  `PropertyMovedToConfigDeprecation` warnings).

### Added
- `ODS_API.Concept_SCD` and `Organisation_SCD` refreshed, with `business_key` set (UKHFD lists
  none); the integration tests build this project's own models of them over synthetic tables.
- The organisation tree over `ODS_API` (`models/organisation/`, docs/organisation.md): roles,
  relationships, successions with the final successor, organisations with their authority, parent
  and region, the tree's links and paths (ETL01's `OrganisationDescendent`) and the dissemination
  view, keyed by ODS code. Its rules, provider roles and London anchors are seeds
  (`lookups__organisation_tree_rule`, `lookups__organisation_role_group`,
  `lookups__dissemination_anchor`). Integration tests build it over a synthetic ODS network.
- Seeds `lookups__hosted_provider` and `lookups__organisation_relationship_mapping` (from ETL01),
  documented and tested, loaded into the `lookups` schema.
- `business_key` table setting, for a table `SCD_Business_Key_Columns` has no row for.
- `ODS_API.Concept_SCD` and `ODS_API.Organisation_SCD` get generated models; the 11 `ODS_API`
  entries set `source_db: ODS_API`, the label UKHFD's catalogue gives them.
- `model: false` table setting: declares a UKHFD table as a dbt source, with its columns and data
  types, for hand-written models, without a generated model or the SCD checks. Nine `ODS_API`
  objects are configured this way; **run `lds-reference refresh`** to add them to
  `metadata/ukhd.json` and generate their sources.
- Environments ([docs/environments.md](docs/environments.md)): `test`, `uat` and `prod` targets in
  `profiles/profiles.yml` (service user, key-pair sign-in, every value from the environment).
  Deployed targets use plain schema names (`ukhd`); `dev` keeps `dbt_<user>_ukhd`
  (`macros/generate_schema_name.sql`, var `lds_reference_deployed_targets`). Resolves Q3.
- `scripts/deploy.sh --target <env> [--dry-run]`, and `azure-pipelines.yml`: test on merge to
  `main`, uat then approved prod on release tags. Pipeline names are `TBC_` placeholders.
- `scripts/snowflake-setup.sh`: prints the SQL for one environment's database, warehouse, `READER`
  and `WRITER` database roles and grants. It never connects. With no names it sets up the
  environment `.env` describes; the warehouse is named for the database and its size
  (`<database>_WH_XS`).
- `dbt run-operation check_environment`: checks, read-only, that the target's role can use the
  warehouse, database, `WRITER` role and UKHFD share. `scripts/deploy.sh` runs it before test,
  uat and prod builds.
- Models for the 93 current SCD tables ETL01 reads, with `metadata/ukhd.json`.
- `lds-reference refresh` reports each step as it goes (signing in, each view read, with row
  counts and timings), instead of appearing to hang.
- `is_kept_on_discontinue` table setting: keeps presenting a table UKHFD has discontinued, with
  UKHFD's date and note in its description. `refresh` reads `Release_Details.Discontinued_Tables`.
  The 11 discontinued tables ETL01 reads are commented out of `config/ukhd.yml` until decided.
- `lds-reference refresh` closes its Snowflake connection, and always logs out (silencing the
  connector's warning about `enable_server_session_keep_alive_auto_detection`).
- `.env.example` and "Connecting to Snowflake" steps in `docs/configuration.md`.
- Project scaffold: dbt project `lds_reference`, Snowflake profile read from environment
  variables, documentation (`docs/`), CI.
- `lds-reference refresh`: reads UKHFD's `Release_Details` views and `INFORMATION_SCHEMA.COLUMNS`
  (or CSV exports of them) into `metadata/ukhd.json` for the configured tables.
- `lds-reference generate`: writes, for each table in `config/ukhd.yml`, a current-version model
  and, when asked, a `__history` model, each with its own YAML documenting every column and its
  tests. Refuses discontinued or renamed tables and unusable column names.
- Macros `ukhd_current` and `ukhd_history`; open period ends filled with `1900-01-01` and
  `9999-12-31` (dbt variables); tests `unique_key`, `one_latest_per_key`, `contiguous_periods`.
- `config/ukhd.yml` lists the 104 SCD tables the ETL01 Dictionary service reads (metadata not yet
  refreshed, so no models yet).
- Integration tests on DuckDB with synthetic UKHFD tables and expected results.
