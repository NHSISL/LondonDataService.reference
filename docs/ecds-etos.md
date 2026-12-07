# ECDS Technical Output Specification (ETOS)

UKHD's `ECDS_TOS.Code_Sets` holds every Emergency Care Data Set Technical Output Specification
file it has loaded: each row is one code on one sheet (`Sheet_Name`) of one file (`File_Name`).
It has no SCD columns, so it is a source only (`model: false`). ETL01's `Publish.ECDS_ETOS_*`
procedures made a table per sheet of the latest file; the hand-written models in
`models/ecds_etos/` do the same, in schema `ecds_etos`, named without the model's `ecds_etos__`
([names](design.md#names-in-snowflake)).

## `ecds_etos__code_set`

Every row of the latest file: the file with the latest `Created_Date` (the one UKHD loaded
last). Columns are typed as ETL01 typed them: the `Flag_*` columns are booleans (`is_allergy`,
`is_injury`, ...), `Sort1` to `Sort4` small integers, each null where the text doesn't convert.
`is_active` is ETL01's `dv_IsActive`: false if `REFSET_UniqueID` is `Code deprecated` or
`Valid_To` is on or before the day of the build, true otherwise.

## A table per sheet

Each `ecds_etos__<sheet>` model is the rows of the sheet whose name ends with its YAML's
`config.meta.etos_sheet` (ETL01: `Sheet_Name LIKE '%<sheet>'`), one row per SNOMED code, with the
columns every sheet has and those `config.meta.etos_columns` adds.

| Model | Sheet ends | Extra columns | ETL01 `ECDS_ETOS.` |
|---|---|---|---|
| `ecds_etos__accessible_information_professional_required` | `ACCESSIBLE INFO PROF REQ` | | `AccessibleInformationProfessionalRequired` |
| `ecds_etos__accommodation_status` | `ACCOMMODATION STATUS` | | `AccomodationStatus` |
| `ecds_etos__acuity` | `ACUITY` | | `Acuity` |
| `ecds_etos__arrival_mode` | `ARRIVAL MODE` | | `ArrivalMode` |
| `ecds_etos__attendance_source` | `ATTENDANCE SOURCE` | | `AttendanceSource` |
| `ecds_etos__chief_complaint` | `CHIEF COMPLAINT` | pain, injury, male, female flags | `ChiefComplaint` |
| `ecds_etos__coded_assessment_tool_type` | `CODED ASSESSMENT TOOL TYPE` | | `CodedAssessmentToolType` |
| `ecds_etos__coded_finding` | `CODED FINDING` | | `CodedFinding` |
| `ecds_etos__coded_observation` | `CODED OBSERVATION` | | `CodedObservation` |
| `ecds_etos__comorbidity` | `COMORBIDITY` | | `Comorbidity` |
| `ecds_etos__diagnosis` | `DIAGNOSIS` | groups 2 and 3, seven flags, ICD-10 and ICD-11 mappings | `Diagnosis` |
| `ecds_etos__diagnosis_qualifier` | `DIAGNOSIS QUALIFIER` | | `DiagnosisQualifier` |
| `ecds_etos__discharge_destination` | `DISCHARGE DESTINATION` | | `DischargeDestination` |
| `ecds_etos__discharge_follow_up` | `DISCHARGE FOLLOW UP` | | `DischargeFollowUp` |
| `ecds_etos__discharge_status` | `DISCHARGE STATUS` | | `DischargeStatus` |
| `ecds_etos__injury_activity_status` | `INJURY ACTIVITY STATUS` | | `InjuryActivityStatus` |
| `ecds_etos__injury_activity_type` | `INJURY ACTIVITY TYPE` | | `InjuryActivityType` |
| `ecds_etos__injury_drug_alcohol` | `INJURY DRUG ALCOHOL` | | `InjuryDrugAlcohol` |
| `ecds_etos__injury_intent` | `INJURY INTENT` | | `InjuryIntent` |
| `ecds_etos__injury_mechanism` | `INJURY MECHANISM` | | `InjuryMechanism` |
| `ecds_etos__interpreter_language` | `INTERPRETER LANGUAGE` | | `InterpreterLanguage` |
| `ecds_etos__investigation` | `INVESTIGATION` | PbR category, HRG grouping mappings | `Investigation` |
| `ecds_etos__place_of_injury` | `PLACE OF INJURY` | | `PlaceofInjury` |
| `ecds_etos__referred_to_service` | `REFERRED TO SERVICE` | | `ReferredToService` |
| `ecds_etos__safeguarding` | `SAFEGUARDING` | | `Safeguarding` |
| `ecds_etos__sickness_absence_category` | `SICKNESS ABSENCE CATEGORY` | | `SicknessAbsenceCategory` |
| `ecds_etos__spoken_language` | `SPOKEN LANGUAGE` | | `SpokenLanguage` |
| `ecds_etos__treatment` | `TREATMENT` | PbR category, HRG grouping mappings | `Treatment` |

When the specification adds a sheet, the test `assert_ecds_etos__every_sheet_has_a_model` warns
with its name. To present it: add `models/ecds_etos/ecds_etos__<sheet>.sql` (the one line
`{{ lds_reference.ecds_etos_sheet() }}`) and its entry in `_ecds_etos__models.yml`, with
`config.meta.etos_sheet` and any `etos_columns`.

## Differences from ETL01

- ETL01's merges never deleted, so a code dropped from the specification stayed in its table.
  These models hold the latest file only.
- `is_active` is worked out when the model is built, as ETL01's was when its procedure ran; a
  code whose `Valid_To` passes between builds stays active until the next build.
- The flags are converted with Snowflake's `try_cast(... as boolean)`, which reads `1`, `0`,
  `true`, `false`, `yes`, `no` and the like; SQL Server's `TRY_CONVERT(BIT, ...)` read numbers
  and `true` and `false` only.
