# Migrating from the ETL01 Dictionary service

The Dictionary service runs on SQL Server on a VM (ETL01). It reads UKHD tables, turns them into
current-version (SCD1) tables, and in places cleans, unions and fans them out. Its organisation
tree is copied to Synapse, where the engine (`lds.core.engine`) reads it. This project replaces it
in Snowflake.

## What ETL01 reads

ETL01's dependency map lists 143 UKHFD objects. ETL01 names a UKHFD schema `UKHD_<Schema>`; in the
share it is `<Schema>`, and the table is `dim_<Table>`.

| Group | Count | Handled by | Status |
|---|---|---|---|
| UKHD `_SCD` tables, current | 93 | The generator: listed in `config/ukhd.yml` (92; `ODS.SHAs_ITClusters_GORs_SCD` is not presented: see the Resolved decisions in [open-questions.md](open-questions.md)) | Configured and refreshed |
| UKHD `_SCD` tables UKHFD marks discontinued | 11 | `SNOMED.Ref_Set_Complex_Map_SCD` kept frozen; the other 10 commented out in `config/ukhd.yml` | Q14 |
| UKHD tables without SCD columns (Ordnance Survey output areas, LSOAs and MSOAs; OPCS-4; ICD-10; PbR and HRG; GP membership; CQC specialisms) | 31 | The 18 Ordnance Survey tables: sources for `geography__output_area` ([geography.md](geography.md)); `PbR.APC_and_OPROC`, `PbR_v2.APC_and_OPROC` and the two maternity price tables: sources for `hrg__trim_point` ([hrg.md](hrg.md)); the ICD-10 and OPCS-4 tables: sources for `icd10__diagnosis` and `opcs4__procedure` ([icd10-opcs4.md](icd10-opcs4.md)); the rest: pass-through models (to build) | Q4 |
| `ODS_API` | 8 (of 11 in the share) | `Concept_SCD` and `Organisation_SCD`: generated models; the rest: sources (`model: false`) for hand-written models | Q15 |

The 31 tables without SCD columns:
`CQC.Locations_LinkTable_Specialisms`, `ICD10.Codes_And_Titles_And_MetaData`,
`ODS.GP_Practices_Membership`, `ODS.GPs_Membership`, `OPCS4.Codes_And_Titles`, `OPCS4.Meta_Data`,
`OPCS4.OPCS4_Chapter`, `PbR.APC_and_OPROC`, `PbR.HRG4_Chapter`, `PbR.HRG4_SubChapter`,
`PbR_v2.APC_and_OPROC`, `PbR_v2.Maternity_Prices_Delivery_Phase_6_Level`,
`PbR_v2.Maternity_Prices_Mapping_HRGs_To_6_Payment_Levels`, and 18 `Ordnance_Survey` tables
(`LSOA_2011`, `LSOA_DEC_2021_EW_BFE`, `LSOA_FEB_2004`, `MSOA_2011`, `MSOA_AUG_2004`,
`MSOA_DEC_2021_EW_BFE`, the 2001, 2011 and 2021 population-weighted centroids of LSOAs, MSOAs and
OAs, and the 2001, 2011 and 2021 OA boundaries).

The `ODS_API` objects ETL01 reads: `Concept_SCD`, `Organisation_Date`, `Organisation_SCD`, `Rel`,
`Rel_Date`, `Role`, `Role_Date`, `Succ`. All 11 in the share are configured as sources, adding
`Organisation_Contact`, `Other` and `Register`.

The organisation tables ETL01 built from them (`dbo.Organisation`, `OrganisationRole`,
`OrganisationRelationship`, `OrganisationSuccessor`, `OrganisationDescendent` and the
`NELCSU.OrganisationDisseminationDescendent` view) are the models in `models/organisation/`
([organisation.md](organisation.md)), keyed by ODS code instead of surrogate keys.

ETL01's `Staged.NELCSU_HostedProvider2` and `Meta.OrganisationRelationshipMapping` are seeds in
`seeds/lookups/` ([design.md](design.md#lookups-seeds)); the hosted provider list is keyed by
organisation code instead of ETL01's surrogate keys.

## ETL01's Dictionary tables

[`config/etl01_dictionary.yml`](../config/etl01_dictionary.yml) lists every base table of ETL01's
Dictionary database (288, from its `INFORMATION_SCHEMA.COLUMNS`, Dec 2026; names only), and what
replaces each. Two rules decide it (owner, Dec 2026):

- **No surrogate keys.** ETL01's `SK_` columns don't exist in the new build: models are keyed by
  codes (ODS codes, SNOMED ids, Data Dictionary codes). A test fails if any model has an `sk_`
  column.
- **Required only if an active dataset relies on it.** A table is not rebuilt just because ETL01
  has it. Each table names the dataset families that use it (`used_by`); it is required if any of
  them is active.

Dataset families (`datasets` in the file):

| Active | Not active | Not yet confirmed (Q33) |
|---|---|---|
| `platform` (the engine's organisation tree, lds.datapoints), `sus` (APC and OP), `mhsds`, `units` (UCUM) | `mhldds`, `commissioning` (attribution was for the 2020/21 CCG to ICB merges), `finance_activity` (F&A, SLAM) | `ae_cds`, `ecds`, `ers`, `primary_care`, `prescribing`, `pds`, `cqc`, `geography`, `calendar`, `local_groupings` (each table reviewed on its own, Q35) |

| Status | Tables |
|---|---|
| Built: a model replaces it | 113 |
| Required, no model yet: a family in `used_by` is active | 76 |
| Undecided, no model: its families are not yet confirmed | 32 |
| Not required: every family in `used_by` is inactive | 39 |
| Not required: replication and system tables, backups, ETL01's own catalogue and surrogate-key registers, NEL CSU business configuration, geometry | 28 |

`tools/tests/test_etl01_dictionary.py` checks that every table is listed once, that each model it
names exists, that no model replaces a table only inactive families use, and that the lists below
match the file. The `used_by` families are a first reading from table names and columns: correct
them where a table serves another dataset.

### Required, no model yet

To build, keyed by codes, from UKHFD where it has the code list:

- `platform`: `dbo.OrganisationFormerName`, `dbo.OrganisationHierarchyPractice`,
  `dbo.OrganisationMatrixPractice`, `dbo.OrganisationStatus`, `dbo.OrganisationType`,
  `dbo.PracticeMatrix`, `dbo.STP` (practice and LSOA to ICB: Q34)
- `sus`: `dbo.AdminCategories`, `dbo.Consultant`, `dbo.ConsultantProvider` (both from a
  discontinued ODS table, Q14), `dbo.OperationStatus`, `dbo.OverseasVisitorStatusClassification`,
  `dbo.PatientClassification`, `dbo.SUSTariffTypes` (Q38), `IP.AdmissionMethods`, `IP.AdmissionType`,
  `IP.DischargeDestination`, `IP.DischargeMethod`, `IP.FirstRegularDayOrNightAdmission`,
  `IP.LastEpisodeInSpellIndicator`, `IP.NeoNatalCareLevel`, `IP.SourceOfAdmissions`,
  `OP.AttendanceOutcomes`, `OP.AttendanceTypes`, `OP.DNAIndicators`,
  `OP.MedicalStaffTypeSeeingPatient`, `OP.PriorityType`
- `sus` and `mhsds` (and `primary_care`): `dbo.Ethnicity`, `dbo.Ethnicity2`, `dbo.EthnicityCode`,
  `dbo.Gender`, `DQS.EthnicityReplaced`
- `mhsds` (those also in CDS v6-3 are `sus` too): `dbo.CarerSupportIndicator`,
  `dbo.ProfessionalRegistrationBody`,
  `MH.AccommodationStatus`, `MH.AssessmentType`, `MH.AttendedIndicator`,
  `MH.DelayedDischargeReason`, `MH.EmploymentStatus`, `MH.EpisodeType`, `MH.EventType`,
  `MH.HCPConsultationMedium`, `MH.HCPContactSubject`, `MH.HoursWorked`, `MH.MaritalStatus`,
  `MH.MentalCategory`, `MH.MHClinicalTeam`, `MH.MHCTAssessmentReason`, `MH.PbrCareCluster`,
  `MH.PbrCareClusterEndReason`, `MH.PbrCareClusterReview`, `MH.PbrCareClusterReviewPeriod`,
  `MH.PbrCareClusterSuperClass` (the five care cluster tables: Q37), `MH.Rating`, `MH.RatingGroup`,
  `MH.RatingValue`, `MH.ReferralEndReason`, `MH.ReferralRequestStatus`, `MH.ReferralSource`,
  `MH.ReviewAbuseQuestion`, `MH.SettledAccommodation`, `MH.SpellEndReason`, `MH.SSAssessmentType`,
  `MH.StaffJobRole`, `MH.StaffMainSpecialty`, `MH.StaffOccupation`, `MH.WardStayIntAgeGroup`,
  `MH.WardStayIntClinicalCare`, `MH.WardStaySecurity`
- `units`: `UCUM.BaseUnit`, `UCUM.Prefix`, `UCUM.Unit`, and ETL01's own `dbo.Unit`,
  `dbo.UnitAlternativeSymbol`, `dbo.UnitConversion`, `dbo.UnitMapping` (Q36)

### Undecided, no model

- `ae_cds`: `AE.ArrivalModes`, `AE.AttendanceCategories`, `AE.AttendanceDisposals`,
  `AE.DepartmentNames`, `AE.Diagnosis`, `AE.HRGBand`, `AE.IncidentLocations`, `AE.Investigations`,
  `AE.Treatments`
- `cqc`: `CQC.RatingScore`, `CQC.RegulatedActivity`
- `local_groupings` (Q35): `dbo.Age`, `dbo.AgeBand`, `dbo.AgeBand_GP`,
  `dbo.AgeBand_StandardPopulation`, `dbo.CostBand`, `dbo.Staff`
- `calendar`: `dbo.DateBankHoliday`, `dbo.Dates`, `dbo.Times`
- `geography`: `dbo.ElectoralWard` (Q26), `dbo.ONSAreaCollections`, `dbo.ONSCodeEquivalent`,
  `dbo.OrganisationONSCode`, `dbo.Wards`
- `prescribing`: `dbo.PrescribingSetting`
- `primary_care`: `dbo.Language` (in no CDS v6-3 APC or OP message), `dbo.ResidentialInstitute`,
  `DQS.ConsultationLocation`, `DQS.ReadCodesReplaced`
- `pds`: `Exeter.Deducted_Reason`, `Exeter.DeductedReason_AreaCodes`

### CDS v6-3 data elements

Which SUS tables are needed comes from the elements the CDS v6-3 messages carry ([cds-v6-3.md](cds-v6-3.md)): the submission
schema in the NHS Data Dictionary, not SUS's output (Dec 2026: type 020, outpatients, and types 120
to 200, admitted patient care; 236 data elements). Each table's `data_elements` in the map names
the elements that carry its codes. From them:

- Used by CDS v6-3, so required by `sus`: admin category, patient classification, admission method and source, discharge method and destination, first
  regular day or night admission, last episode in spell, neonatal level of care, outpatient
  attendance outcome, first attendance, attendance status, priority type, ethnic category,
  stated gender and phenotypic sex, carer support indicator, professional registration
  issuer, marital status, the ward stay's intended age group, clinical care intensity and security
  level, UCUM units. Already built: activity location type, treatment function and main specialty,
  RTT period status, intended management, service type requested, source of referral, Mental
  Health Act legal status, ICD-10, OPCS-4.
- In no CDS v6-3 message (Q38): `dbo.OverseasVisitorStatusClassification` (CDS v6-3 carries the
  charging category instead), `dbo.OperationStatus`, `OP.MedicalStaffTypeSeeingPatient`,
  `dbo.Language`; `dbo.SUSTariffTypes` and `IP.AdmissionType` are SUS's or ETL01's derivations;
  `dbo.Consultant` and `ConsultantProvider` (CDS identifies care professionals by registration
  entry identifier).
- 44 coded elements have no ETL01 table; all are to be presented (owner, Dec 2026), each listed
  with its format, number of codes and UKHFD table in [cds-v6-3.md](cds-v6-3.md): critical care (level, unit function and bed configuration,
  admission source and type, source location, discharge status, destination and location,
  activity, organ systems supported), maternity (delivery method and place, onset, anaesthetic,
  live or still birth, number of babies, resuscitation, person conducting delivery), outpatient
  consultation mechanism and type, booking reason, the NHS number status indicator, withheld
  identity reason, present on admission, psychiatric patient status, ward availability and sex,
  and yes/no indicators.
- UKHFD's `Data_Dictionary` schema has a table for 75 of the 77 coded elements (71 tables, 8 of
  them configured); the two anaesthetic codes, derived from two attributes, have none (Q40).
- `ETHNIC CATEGORY 2021` is not yet approved and not to be submitted; UCUM units and
  `DATA ABSENT REASON` (FHIR) use external code systems.

### MHSDS, MSDS and CSDS data elements

The same for the Mental Health, Maternity and Community Services Data Sets
([data-dictionary-elements.md](data-dictionary-elements.md)): 218 coded elements (116 in MHSDS, 64
in MSDS, 70 in CSDS), from the NHS Data Dictionary's data set pages (Dec 2026). With CDS v6-3,
`config/data_dictionary_elements.yml` lists 273 coded elements, 221 of them with no ETL01 table;
213 UKHFD tables hold their codes (8 configured so far, 205 to configure).

- ETL01's `MH.*` tables are linked to the MHSDS elements they decode (`data_elements`); five of
  them by meaning only, to confirm, and 13 (with the care clusters, Q37) decode no current MHSDS
  element (Q41).
- Tables whose elements MSDS or CSDS carry list `msds` or `csds` in `used_by`. Whether those data
  sets are active is Q33; no table is required by them alone yet.
- UKHFD's tables for admission method, discharge method and destination, accommodation status
  code and consultation medium used are discontinued; their replacements are to confirm (Q42).
- Not listed, as they have no Data Dictionary code list: the GP practice of registration (ODS
  codes), language, occupation and ward codes, SNOMED CT coded entries, UCUM units.

### The output schemas

NECS's store, which the service extracts SUS, MHSDS, MSDS and CSDS from, names the Data
Dictionary element of most columns in its extended properties (Dec 2026). Matched by name, 286 of
the listed elements appear in those outputs (`outputs` in `config/data_dictionary_elements.yml`).
The 35 that do not are newer names whose older names the output still uses (for example
METHOD OF ADMISSION, still ADMISSION METHOD CODE there).

The output adds 48 coded elements that no current submission schema carries
([data-dictionary-elements.md](data-dictionary-elements.md#output-only-elements)): older names
(ETHNIC CATEGORY CODE, PERSON GENDER CODE CURRENT, INTENDED AGE GROUP, OUTCOME OF ATTENDANCE
CODE), retired elements (care clusters, clustering tool, delayed discharge reason, transforming
care, smoking status) and CDS header fields. UKHFD has tables for 42 of them; six have none
(Q43). With them, 321 elements are listed, held in 241 UKHFD tables (8 configured, 233 to
configure).

This settles which ETL01 tables the outputs still use: the SUS output carries overseas visitor
status classification, operation status, medical staff type seeing patient and consultant code
(Q38); the MHSDS output carries the care clusters (Q37), the clustering tool assessment reason, the
CPA review abuse question and the care professional job role (Q41). Columns NHSD derives (age
bands, validity flags, pathway levels) and local codes have no Data Dictionary page and are not
listed.

## ETL01's own models

Beyond the current versions of UKHD tables, ETL01's `Publish` procedures build models of their
own. Those rebuilt here:

| ETL01 | Here |
|---|---|
| `E-Referral.*`: 22 code lists split out of EBSX03 by `Usage`; organisation roles, service clinic types and polling days split out of their lists | `models/e_referral/` ([e-referral.md](e-referral.md)) |
| `NHSD_SnomedReportingModel.*`: NHS Digital's SNOMED CT reporting model, transitive closure included | `models/snomed_reporting_model/` ([snomed.md](snomed.md)) |
| Organisation tables | `models/organisation/` ([organisation.md](organisation.md)) |
| `ECDS_ETOS.*`: a table per sheet of the latest ECDS Technical Output Specification | `models/ecds_etos/` ([ecds-etos.md](ecds-etos.md)) |
| `dbo.OutputArea`: OAs, LSOAs and MSOAs for 2001, 2011 and 2021 | `models/geography/` ([geography.md](geography.md)), without geometry, with MSOA names |
| `Snomed.Ref_Set_Complex_Map` | `ukhd__snomed.ref_set_complex_map`, generated; kept frozen though discontinued (`is_kept_on_discontinue: true`) |
| `DM+D.VirtualMedicinalProduct`, `VirtualMedicinalProductPack`, `ActualMedicinalProduct`, `ActualMedicinalProductPack` | `models/dm_plus_d/` ([dm-plus-d.md](dm-plus-d.md)) |
| `dbo.BNF_Chapter`, `dbo.BNF_Substance_Product_Presentation` | `models/bnf/` ([bnf.md](bnf.md)), without NICE's chapter list |
| `dbo.HRGTrimPoint` | `models/hrg/` ([hrg.md](hrg.md)), from `PbR.APC_and_OPROC` (Q25) and the maternity prices |
| `dbo.ReadCodes` (Read v2 and CTV3) | `models/read_codes/` ([read-codes.md](read-codes.md)), with the CTV3 hierarchy from UKHFD rather than ETL01's staged copy |
| `Snomed.Code`, `Concept`, `Description`; `Meta.SnomedModule`, `SnomedDefinitionStatus`, `SnomedConceptType` | `models/snomed/` ([snomed.md](snomed.md#etl01s-snomed-tables)) |
| `dbo.Postcode`, `dbo.PartialPostcode` | `models/postcode/` ([postcode.md](postcode.md)), with 2021 census areas |
| `dbo.ElectoralWard` | Not rebuilt: its source was discontinued in 2017 (Q26) |
| `dbo.Diagnosis` (ICD-10), `dbo.Procedure` (OPCS-4) | `models/icd10/`, `models/opcs4/` ([icd10-opcs4.md](icd10-opcs4.md)), without the OPCS-4 flags (Q30) |
| `Publish.cqc_Location` | `ukhd__cqc.locations`, generated: the current `CQC.Locations_SCD`, as ETL01's copy (which dropped the JSON columns) |

`Snomed.Primary_Care_Domain_Ref_Set` is `ukhd__primary_care_domain.ref_set`. ETL01 also gave each
row `ActiveFrom` and `FirstCreated` (from its first version) and `ActiveTo`; every version is in
`ukhd__primary_care_domain.ref_set__history` (`history: true`), so a row's first `effective_from`
and its periods come from there.

## Discontinued tables ETL01 reads

UKHFD no longer updates these (from `Release_Details.Discontinued_Tables`). Each is commented out
in `config/ukhd.yml` but `SNOMED.Ref_Set_Complex_Map_SCD`, kept; to keep another, restore its entry
with `is_kept_on_discontinue: true`.

| Table | Discontinued | UKHFD's note |
|---|---|---|
| `ODS.All_Consultants_SCD` | 2025-10-01 | Use `ODS_Replica.All_Consultants_With_Each_Location_And_Specialty_SCD` and derive the name for a chosen location |
| `ODS.Care_Trusts_And_Sites_SCD` | 2026-03-09 | The data is in `Care_Trusts_SCD` and `Care_Trust_Sites_SCD` |
| `ODS.Default_Codes_SCD` | 2026-02-17 | ODS TRUD packs discontinued |
| `ODS.General_Dental_Practices_Closed_SCD` | 2026-02-17 | ODS TRUD packs discontinued; history is in `ODS_Replica.General_Dental_Practices_SCD` |
| `ODS.Local_Authorities_SCD` | 2015-03-13 | Use the `ODS_API` schema |
| `ODS.Local_Authority_Sites_SCD` | 2015-03-13 | Use the `ODS_API` schema |
| `ODS.Orgs_Closed_Since_1991_SCD` | 2026-02-17 | ODS TRUD packs discontinued |
| `ODS.Primary_Care_Trust_Sites_SCD` | 2015-03-13 | Use the `ODS_API` schema |
| `ODS.Prisons_Eng_And_Wal_SCD` | 2026-02-17 | ODS TRUD packs discontinued; see the `ODS_API` schema |
| `ODS.Ward_Health_Matrix_SCD` | 2017-08-27 | Not expected again; see the `ONS_Codes` schema |
| `SNOMED.Ref_Set_Complex_Map_SCD` | 2017-10-01 | (none) |

## Still to do

- Generate and build the models for the 92 current tables presented (`docs/adding-a-table.md`, steps 4 to 7).
- Decide, for each discontinued table, whether to keep it, replace it, or drop it (Q14).
- Build the 76 required tables with no model yet, starting with the `platform` ones, and confirm
  the remaining dataset families (Q33) ([ETL01's Dictionary tables](#etl01s-dictionary-tables)).
- Rebuild ETL01's cleaning, union and fan-out steps as models on top of the generated ones, starting
  with the organisation tree the engine needs.
