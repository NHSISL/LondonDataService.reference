# CDS v6-3 data elements with code lists

The coded data elements the Commissioning Data Set v6-3 messages carry, from the NHS Data
Dictionary (Dec 2026): type 020 (outpatients, OP) and types 120 to 200 (admitted patient care,
APC). This is the submission schema, not SUS's output. "National Codes" counts the rows of the
element page's code table (it can include retired codes). The last column is the ETL01 Dictionary
table that decodes the element, from `data_elements` in `config/etl01_dictionary.yml`, and the
model that replaces it here. See [migration.md](migration.md#cds-v6-3-data-elements).

Every coded element is to be presented (owner, Dec 2026). `config/data_dictionary_elements.yml`
names the UKHFD table that holds each one's codes, once found (Q40).

Elements without a fixed code list (dates, times, identifiers, names, addresses, organisation
codes, postcodes, ICD-10, OPCS-4 and SNOMED CT codes, counts, measurements) are not listed.

| Data element | Messages | Format | Codes | ETL01 table → model |
|---|---|---|---|---|
| ACTIVITY LOCATION TYPE CODE | all | an3 | 46 National Codes | `dbo.ActivityLocationType` → `data_dictionary__activity_location_type_code` |
| ACTIVITY TREATMENT FUNCTION CODE | OP; APC 120, 130, 140, 180, 190, 200 | an3 | 186 National Codes | `dbo.Specialties` → `data_dictionary__main_specialty_code`, `data_dictionary__treatment_function_code` |
| ADMINISTRATIVE CATEGORY CODE | OP | an2 | 6 National Codes | `dbo.AdminCategories` (no model yet) |
| ADMINISTRATIVE CATEGORY CODE (ON ADMISSION) | APC 120, 130, 140, 180, 190, 200 | an2 | 6 National Codes | `dbo.AdminCategories` (no model yet) |
| ADMISSION SOURCE (HOSPITAL PROVIDER SPELL) | APC 120, 130, 140, 180, 190, 200 | an2 | 17 National Codes | `IP.SourceOfAdmissions` (no model yet) |
| ANAESTHETIC GIVEN DURING LABOUR OR DELIVERY CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 9 National Codes | None (to add, Q40) |
| ANAESTHETIC GIVEN POST LABOUR OR DELIVERY CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 9 National Codes | None (to add, Q40) |
| APPOINTMENT BOOKED REASON | OP | an1 | 3 National Codes | None (to add, Q40) |
| ATTENDANCE STATUS | OP | an1 | 6 National Codes | `OP.DNAIndicators` (no model yet) |
| CARE PROFESSIONAL MAIN SPECIALTY CODE | OP; APC 120, 130, 140, 180, 190, 200 | an3 | 97 National Codes | `dbo.Specialties` → `data_dictionary__main_specialty_code`, `data_dictionary__treatment_function_code` |
| CARER SUPPORT INDICATOR | OP; APC 130, 140, 160, 190, 200 | an2 | 2 National Codes | `dbo.CarerSupportIndicator` (no model yet) |
| CONSULTATION MECHANISM | OP | an2 | 11 National Codes | None (to add, Q40) |
| CONSULTATION TYPE | OP | an2 | 2 National Codes | None (to add, Q40) |
| CRITICAL CARE ACTIVITY CODE | APC 120, 130, 140, 180, 190, 200 | an2 | 68 National Codes | None (to add, Q40) |
| CRITICAL CARE ADMISSION SOURCE | APC 120, 130, 140, 180, 190, 200 | an2 | 5 National Codes | None (to add, Q40) |
| CRITICAL CARE ADMISSION TYPE | APC 120, 130, 140, 180, 190, 200 | an2 | 6 National Codes | None (to add, Q40) |
| CRITICAL CARE DISCHARGE DESTINATION | APC 120, 130, 140, 180, 190, 200 | an2 | 6 National Codes | None (to add, Q40) |
| CRITICAL CARE DISCHARGE LOCATION | APC 120, 130, 140, 180, 190, 200 | an2 | 10 National Codes | None (to add, Q40) |
| CRITICAL CARE DISCHARGE STATUS | APC 120, 130, 140, 180, 190, 200 | an2 | 11 National Codes | None (to add, Q40) |
| CRITICAL CARE LEVEL | APC 120, 130, 140, 180, 190, 200 | an2 | 4 National Codes | None (to add, Q40) |
| CRITICAL CARE SOURCE LOCATION | APC 120, 130, 140, 180, 190, 200 | an2 | 12 National Codes | None (to add, Q40) |
| CRITICAL CARE UNIT BED CONFIGURATION | APC 120, 130, 140, 180, 190, 200 | an2 | 4 National Codes | None (to add, Q40) |
| CRITICAL CARE UNIT FUNCTION | APC 120, 130, 140, 180, 190, 200 | an2 | 22 National Codes | None (to add, Q40) |
| DATA ABSENT REASON (FHIR R4) | all | max an20 | FHIR R4 value set data-absent-reason | — |
| DELIVERY METHOD CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 10 National Codes | None (to add, Q40) |
| DELIVERY PLACE CHANGE REASON CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 8 National Codes | None (to add, Q40) |
| DELIVERY PLACE TYPE CODE (ACTUAL) | APC 120, 140, 150, 160, 180, 200 | an1 | 10 National Codes | None (to add, Q40) |
| DELIVERY PLACE TYPE CODE (INTENDED) | APC 120, 140, 150, 160, 180, 200 | an1 | 10 National Codes | None (to add, Q40) |
| DESTINATION OF DISCHARGE (HOSPITAL PROVIDER SPELL) | APC 120, 130, 140, 180, 190, 200 | an2 | 22 National Codes | `IP.DischargeDestination` (no model yet) |
| DIAGNOSIS SCHEME IN USE (COMMISSIONING DATA SET) | OP; APC 120, 130, 140, 180, 190, 200 | an2 | One code (02, ICD-10) | — |
| DIRECT ACCESS REFERRAL INDICATOR | OP; APC 130, 190 | an1 | 3 National Codes | None (to add, Q40) |
| DISCHARGED TO NHS AT HOME SERVICE INDICATOR | APC 120, 130, 140, 180, 190, 200 | an1 | 3 National Codes | None (to add, Q40) |
| EMED3 FIT NOTE FOLLOW UP ASSESSMENT REQUIRED INDICATOR | OP; APC 130, 190 | an1 | 2 National Codes | None (to add, Q40) |
| EMED3 FIT NOTE ISSUER | OP; APC 130, 190 | an2 | 5 National Codes | None (to add, Q40) |
| ETHNIC CATEGORY | all | an2 | 18 National Codes | `dbo.Ethnicity` (no model yet); `dbo.Ethnicity2` (no model yet); `dbo.EthnicityCode` (no model yet) |
| ETHNIC CATEGORY 2021 | all | max an3 | Not yet approved: not to be submitted | — |
| FIRST ATTENDANCE CODE | OP | an1 | 5 National Codes | `OP.AttendanceTypes` (no model yet) |
| FIRST REGULAR DAY OR NIGHT ADMISSION CODE | APC 130, 190 | an1 | 2 National Codes | `IP.FirstRegularDayOrNightAdmission` (no model yet) |
| INTENDED MANAGEMENT CODE | APC 130, 190 | an1 | 7 National Codes | `IP.IntendedManagement` → `data_dictionary__intended_management` |
| LABOUR OR DELIVERY ONSET METHOD CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 6 National Codes | None (to add, Q40) |
| LAST EPISODE IN SPELL INDICATOR CODE | APC 120, 130, 140, 180, 190, 200 | an1 | 3 National Codes | `IP.LastEpisodeInSpellIndicator` (no model yet) |
| LIVE OR STILL BIRTH CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 5 National Codes | None (to add, Q40) |
| MENTAL HEALTH ACT LEGAL STATUS CLASSIFICATION CODE (ON ADMISSION) | APC 130, 140, 190, 200 | an2 | 27 National Codes | `MH.LegalStatus` → `data_dictionary__mental_health_act_legal_status_classification_code` |
| METHOD OF ADMISSION (HOSPITAL PROVIDER SPELL) | APC 120, 130, 140, 180, 190, 200 | an2 | 19 National Codes | `IP.AdmissionMethods` (no model yet) |
| METHOD OF DISCHARGE (HOSPITAL PROVIDER SPELL) | APC 120, 130, 140, 180, 190, 200 | an1 | 8 National Codes | `IP.DischargeMethod` (no model yet) |
| MULTI-PROFESSIONAL OR MULTI-DISCIPLINARY INDICATION CODE (NATIONAL TARIFF PAYMENT SYSTEM) | OP | an1 | 4 National Codes | None (to add, Q40) |
| NEONATAL LEVEL OF CARE CODE | APC 120, 130, 180, 190 | an1 | 6 National Codes | `IP.NeoNatalCareLevel` (no model yet) |
| NHS NUMBER STATUS INDICATOR CODE | all | an2 | 8 National Codes | None (to add, Q40) |
| NHS NUMBER STATUS INDICATOR CODE (BABY) | APC 140, 160, 200 | an2 | 8 National Codes | None (to add, Q40) |
| NHS NUMBER STATUS INDICATOR CODE (MOTHER) | APC 120, 150, 180 | an2 | 8 National Codes | None (to add, Q40) |
| NUMBER OF BABIES INDICATION CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 7 National Codes | None (to add, Q40) |
| ORGAN SUPPORT MAXIMUM | APC 120, 130, 140, 180, 190, 200 | an2 | No code table on the element page | — |
| ORGAN SYSTEM SUPPORTED | APC 120, 130, 140, 180, 190, 200 | an2 | 9 National Codes | None (to add, Q40) |
| OUT-PATIENT ATTENDANCE OUTCOME | OP | an1 | 5 National Codes | `OP.AttendanceOutcomes` (no model yet) |
| OVERSEAS VISITOR CHARGING CATEGORY | APC 120, 130, 140, 180, 190, 200 | an1 | 8 National Codes | `dbo.OverseasVisitorStatusClassification` (no model yet) |
| OVERSEAS VISITOR CHARGING CATEGORY AT CDS ACTIVITY DATE | OP; APC 120, 140, 150, 160, 180, 200 | an1 | 9 National Codes | `dbo.OverseasVisitorStatusClassification` (no model yet) |
| PATIENT CLASSIFICATION CODE | APC 120, 130, 140, 180, 190, 200 | an1 | 6 National Codes | `dbo.PatientClassification` (no model yet) |
| PATIENT ON PATIENT INITIATED OUT-PATIENT FOLLOW UP PATHWAY INDICATOR AT CDS ACTIVITY DATE | OP | an1 | 2 National Codes | None (to add, Q40) |
| PATIENT SUBJECT TO REMOTE MONITORING INDICATOR AT CDS ACTIVITY DATE | OP | an1 | 2 National Codes | None (to add, Q40) |
| PERSON MARITAL STATUS | APC 130, 140, 160, 190, 200 | an1 | 12 National Codes | `MH.MaritalStatus` (no model yet) |
| PERSON PHENOTYPIC SEX | APC 120, 140, 150, 160, 180, 200 | an1 | 4 National Codes | `dbo.Gender` (no model yet) |
| PERSON STATED GENDER CODE | OP; APC 130, 140, 160, 190, 200 | an1 | 4 National Codes | `dbo.Gender` (no model yet) |
| PRESENT ON ADMISSION INDICATOR | APC 130, 190 | an1 | 4 National Codes | None (to add, Q40) |
| PRIORITY TYPE CODE | OP | an1 | 3 National Codes | `OP.PriorityType` (no model yet) |
| PROCEDURE SCHEME IN USE (COMMISSIONING DATA SET) | OP; APC 120, 130, 140, 180, 190, 200 | an2 | One code | — |
| PROFESSIONAL REGISTRATION ISSUER CODE | all | an2 | 6 National Codes | `dbo.ProfessionalRegistrationBody` (no model yet) |
| PSYCHIATRIC PATIENT STATUS CODE | APC 130, 140, 190, 200 | an1 | 5 National Codes | None (to add, Q40) |
| REFERRAL TO TREATMENT PERIOD STATUS | all | an2 | 17 National Codes | `dbo.RTTPeriodStatus` → `data_dictionary__referral_to_treatment_period_status` |
| REFERRED BY FIRST CONTACT PRACTITIONER INDICATOR | OP | an1 | 3 National Codes | None (to add, Q40) |
| REHABILITATION ASSESSMENT TEAM TYPE | OP; APC 130, 140, 190, 200 | an1 | 4 National Codes | None (to add, Q40) |
| RESPONSIBLE CARE PROFESSIONAL INDICATOR | OP; APC 120, 130, 140, 180, 190, 200 | an1 | 2 National Codes | None (to add, Q40) |
| RESUSCITATION METHOD CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 8 National Codes | None (to add, Q40) |
| SERVICE TYPE REQUESTED CODE | OP | an1 | 3 National Codes | `OP.ServiceTypeRequested` → `data_dictionary__service_type_requested` |
| SOURCE OF REFERRAL FOR OUT-PATIENTS | OP | an2 | 18 National Codes | `OP.SourceOfReferrals` → `data_dictionary__source_of_referral_for_out_patients` |
| STATUS OF PERSON CONDUCTING DELIVERY CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 5 National Codes | None (to add, Q40) |
| UCUM UNIT OF MEASUREMENT | all | max an10 | UCUM (external code system) | `UCUM.BaseUnit` (no model yet); `UCUM.Prefix` (no model yet); `UCUM.Unit` (no model yet) |
| WARD INTENDED AGE GROUP | APC 120, 130, 140, 180, 190, 200 | an1 | 4 National Codes | `MH.WardStayIntAgeGroup` (no model yet) |
| WARD INTENDED CLINICAL CARE INTENSITY | APC 120, 130, 140, 180, 190, 200 | an2 | 18 National Codes | `MH.WardStayIntClinicalCare` (no model yet) |
| WARD INTENDED DAY PERIOD AVAILABILITY | APC 120, 130, 140, 180, 190, 200 | an1 | 8 National Codes | None (to add, Q40) |
| WARD INTENDED NIGHT PERIOD AVAILABILITY | APC 120, 130, 140, 180, 190, 200 | an1 | 8 National Codes | None (to add, Q40) |
| WARD INTENDED SEX OF PATIENTS | APC 120, 130, 140, 180, 190, 200 | an1 | 3 National Codes | None (to add, Q40) |
| WARD SECURITY LEVEL | APC 120, 130, 140, 180, 190, 200 | an1 | 4 National Codes | `MH.WardStaySecurity` (no model yet) |
| WITHHELD IDENTITY REASON | all | an2 | 5 National Codes | None (to add, Q40) |
