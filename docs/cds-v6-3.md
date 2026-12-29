# CDS v6-3 data elements with code lists

The coded data elements the Commissioning Data Set v6-3 messages carry, from the NHS Data
Dictionary (Dec 2026): type 020 (outpatients, OP) and types 120 to 200 (admitted patient care,
APC). This is the submission schema, not SUS's output. "Codes" counts the rows of the element
page's code table (it can include retired codes). "UKHFD table" is the `Data_Dictionary` table
that holds the element's codes (`config/data_dictionary_elements.yml`), matched by the page its
`Source_Notes` names; each has a `data_dictionary__<table>` model. "ETL01" is the
ETL01 Dictionary table that decoded the element (`data_elements` in
`config/etl01_dictionary.yml`), with the model that replaces it here. See
[migration.md](migration.md#cds-v6-3-data-elements).

Every coded element is to be presented (owner, Dec 2026).

Elements without a fixed code list (dates, times, identifiers, names, addresses, organisation
codes, postcodes, ICD-10, OPCS-4 and SNOMED CT codes, counts, measurements) are not listed.

| Data element | Messages | Format | Codes | UKHFD table | ETL01 → model |
|---|---|---|---|---|---|
| ACTIVITY LOCATION TYPE CODE | all | an3 | 46 National Codes | `Activity_Location_Type_Code_SCD` | `dbo.ActivityLocationType` → `data_dictionary__activity_location_type_code` |
| ACTIVITY TREATMENT FUNCTION CODE | OP; APC 120, 130, 140, 180, 190, 200 | an3 | 186 National Codes | `Treatment_Function_Code_SCD` | `dbo.Specialties` → `data_dictionary__main_specialty_code`, `data_dictionary__treatment_function_code` |
| ADMINISTRATIVE CATEGORY CODE | OP | an2 | 6 National Codes | `Administrative_Category_Code_SCD` | `dbo.AdminCategories` → `data_dictionary__administrative_category_code` |
| ADMINISTRATIVE CATEGORY CODE (ON ADMISSION) | APC 120, 130, 140, 180, 190, 200 | an2 | 6 National Codes | `Administrative_Category_Code_SCD` | `dbo.AdminCategories` → `data_dictionary__administrative_category_code` |
| ADMISSION SOURCE (HOSPITAL PROVIDER SPELL) | APC 120, 130, 140, 180, 190, 200 | an2 | 17 National Codes | `Admission_Source_SCD` | `IP.SourceOfAdmissions` → `data_dictionary__admission_source` |
| ANAESTHETIC GIVEN DURING LABOUR OR DELIVERY CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 9 National Codes | None (Q40) | — |
| ANAESTHETIC GIVEN POST LABOUR OR DELIVERY CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 9 National Codes | None (Q40) | — |
| APPOINTMENT BOOKED REASON | OP | an1 | 3 National Codes | `Appointment_Booked_Reason_SCD` | — |
| ATTENDANCE STATUS | OP | an1 | 6 National Codes | `Attendance_Status_SCD` | `MH.AttendedIndicator` → `data_dictionary__attendance_status`; `OP.DNAIndicators` → `data_dictionary__attendance_status` |
| CARE PROFESSIONAL MAIN SPECIALTY CODE | OP; APC 120, 130, 140, 180, 190, 200 | an3 | 97 National Codes | `Main_Specialty_Code_SCD` | `dbo.Specialties` → `data_dictionary__main_specialty_code`, `data_dictionary__treatment_function_code` |
| CARER SUPPORT INDICATOR | OP; APC 130, 140, 160, 190, 200 | an2 | 2 National Codes | `Carer_Support_Indicator_SCD` | `dbo.CarerSupportIndicator` → `data_dictionary__carer_support_indicator` |
| CONSULTATION MECHANISM | OP | an2 | 11 National Codes | `Consultation_Mechanism_SCD` | — |
| CONSULTATION TYPE | OP | an2 | 2 National Codes | `Consultation_Type_SCD` | — |
| CRITICAL CARE ACTIVITY CODE | APC 120, 130, 140, 180, 190, 200 | an2 | 68 National Codes | `Critical_Care_Activity_Code_SCD` | — |
| CRITICAL CARE ADMISSION SOURCE | APC 120, 130, 140, 180, 190, 200 | an2 | 5 National Codes | `Critical_Care_Admission_Source_SCD` | — |
| CRITICAL CARE ADMISSION TYPE | APC 120, 130, 140, 180, 190, 200 | an2 | 6 National Codes | `Critical_Care_Admission_Type_SCD` | — |
| CRITICAL CARE DISCHARGE DESTINATION | APC 120, 130, 140, 180, 190, 200 | an2 | 6 National Codes | `Critical_Care_Discharge_Destination_SCD` | — |
| CRITICAL CARE DISCHARGE LOCATION | APC 120, 130, 140, 180, 190, 200 | an2 | 10 National Codes | `Critical_Care_Discharge_Location_SCD` | — |
| CRITICAL CARE DISCHARGE STATUS | APC 120, 130, 140, 180, 190, 200 | an2 | 11 National Codes | `Critical_Care_Discharge_Status_SCD` | — |
| CRITICAL CARE LEVEL | APC 120, 130, 140, 180, 190, 200 | an2 | 4 National Codes | `Critical_Care_Level_SCD` | — |
| CRITICAL CARE SOURCE LOCATION | APC 120, 130, 140, 180, 190, 200 | an2 | 12 National Codes | `Critical_Care_Source_Location_SCD` | — |
| CRITICAL CARE UNIT BED CONFIGURATION | APC 120, 130, 140, 180, 190, 200 | an2 | 4 National Codes | `Unit_Bed_Configuration_SCD` | — |
| CRITICAL CARE UNIT FUNCTION | APC 120, 130, 140, 180, 190, 200 | an2 | 22 National Codes | `Critical_Care_Unit_Function_SCD` | — |
| DATA ABSENT REASON (FHIR R4) | all | max an20 | FHIR R4 value set data-absent-reason | — | — |
| DELIVERY METHOD CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 10 National Codes | `Delivery_Method_Code_SCD` | — |
| DELIVERY PLACE CHANGE REASON CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 8 National Codes | `Delivery_Place_Change_Reason_SCD` | — |
| DELIVERY PLACE TYPE CODE (ACTUAL) | APC 120, 140, 150, 160, 180, 200 | an1 | 10 National Codes | `Actual_Delivery_Place_SCD` | — |
| DELIVERY PLACE TYPE CODE (INTENDED) | APC 120, 140, 150, 160, 180, 200 | an1 | 10 National Codes | `Intended_Delivery_Place_SCD` | — |
| DESTINATION OF DISCHARGE (HOSPITAL PROVIDER SPELL) | APC 120, 130, 140, 180, 190, 200 | an2 | 22 National Codes | `Destination_Of_Discharge_SCD` | `IP.DischargeDestination` → `data_dictionary__destination_of_discharge` |
| DIAGNOSIS SCHEME IN USE (COMMISSIONING DATA SET) | OP; APC 120, 130, 140, 180, 190, 200 | an2 | One code (02, ICD-10) | — | — |
| DIRECT ACCESS REFERRAL INDICATOR | OP; APC 130, 190 | an1 | 3 National Codes | `Direct_Access_Referral_Indicator_SCD` | — |
| DISCHARGED TO NHS AT HOME SERVICE INDICATOR | APC 120, 130, 140, 180, 190, 200 | an1 | 3 National Codes | `Discharged_To_NHS_At_Home_Service_Indicator_SCD` | — |
| EMED3 FIT NOTE FOLLOW UP ASSESSMENT REQUIRED INDICATOR | OP; APC 130, 190 | an1 | 2 National Codes | `Emed3_Fit_Note_Follow_Up_Assessment_Required_Indicator_SCD` | — |
| EMED3 FIT NOTE ISSUER | OP; APC 130, 190 | an2 | 5 National Codes | `Emed3_Fit_Note_Issuer_SCD` | — |
| ETHNIC CATEGORY | all | an2 | 18 National Codes | `Ethnic_Category_Code_2001_SCD` | `dbo.Ethnicity` → `data_dictionary__ethnic_category_code_2001`; `dbo.Ethnicity2` → `data_dictionary__ethnic_category_code_2001`; `dbo.EthnicityCode` → `data_dictionary__ethnic_category_code_2001` |
| ETHNIC CATEGORY 2021 | all | max an3 | Not yet approved: not to be submitted | — | — |
| FIRST ATTENDANCE CODE | OP | an1 | 5 National Codes | `First_Attendance_SCD` | `OP.AttendanceTypes` → `data_dictionary__first_attendance` |
| FIRST REGULAR DAY OR NIGHT ADMISSION CODE | APC 130, 190 | an1 | 2 National Codes | `First_Regular_Day_Or_Night_Admission_SCD` | `IP.FirstRegularDayOrNightAdmission` → `data_dictionary__first_regular_day_or_night_admission` |
| INTENDED MANAGEMENT CODE | APC 130, 190 | an1 | 7 National Codes | `Intended_Management_SCD` | `IP.IntendedManagement` → `data_dictionary__intended_management` |
| LABOUR OR DELIVERY ONSET METHOD CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 6 National Codes | `Labour_Or_Delivery_Onset_Method_SCD` | — |
| LAST EPISODE IN SPELL INDICATOR CODE | APC 120, 130, 140, 180, 190, 200 | an1 | 3 National Codes | `Last_Episode_In_Spell_Indicator_Code_SCD` | `IP.LastEpisodeInSpellIndicator` → `data_dictionary__last_episode_in_spell_indicator_code` |
| LIVE OR STILL BIRTH CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 5 National Codes | `Live_Or_Still_Birth_SCD` | — |
| MENTAL HEALTH ACT LEGAL STATUS CLASSIFICATION CODE (ON ADMISSION) | APC 130, 140, 190, 200 | an2 | 27 National Codes | `Mental_Health_Act_Legal_Status_Classification_Code_SCD` | `MH.LegalStatus` → `data_dictionary__mental_health_act_legal_status_classification_code` |
| METHOD OF ADMISSION (HOSPITAL PROVIDER SPELL) | APC 120, 130, 140, 180, 190, 200 | an2 | 19 National Codes | `Method_Of_Admission_SCD` | `IP.AdmissionMethods` → `data_dictionary__method_of_admission` |
| METHOD OF DISCHARGE (HOSPITAL PROVIDER SPELL) | APC 120, 130, 140, 180, 190, 200 | an1 | 8 National Codes | `Method_Of_Discharge_SCD` | `IP.DischargeMethod` → `data_dictionary__method_of_discharge` |
| MULTI-PROFESSIONAL OR MULTI-DISCIPLINARY INDICATION CODE (NATIONAL TARIFF PAYMENT SYSTEM) | OP | an1 | 4 National Codes | `Multi_Professional_Or_Multi_Disciplinary_Indication_Code_SCD` | — |
| NEONATAL LEVEL OF CARE CODE | APC 120, 130, 180, 190 | an1 | 6 National Codes | `Neonatal_Level_Of_Care_SCD` | `IP.NeoNatalCareLevel` → `data_dictionary__neonatal_level_of_care` |
| NHS NUMBER STATUS INDICATOR CODE | all | an2 | 8 National Codes | `NHS_Number_Status_Indicator_Code_SCD` | — |
| NHS NUMBER STATUS INDICATOR CODE (BABY) | APC 140, 160, 200 | an2 | 8 National Codes | `NHS_Number_Status_Indicator_Code_SCD` | — |
| NHS NUMBER STATUS INDICATOR CODE (MOTHER) | APC 120, 150, 180 | an2 | 8 National Codes | `NHS_Number_Status_Indicator_Code_SCD` | — |
| NUMBER OF BABIES INDICATION CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 7 National Codes | `Number_Of_Babies_Indication_Code_SCD` | — |
| ORGAN SUPPORT MAXIMUM | APC 120, 130, 140, 180, 190, 200 | an2 | No code table on the element page | — | — |
| ORGAN SYSTEM SUPPORTED | APC 120, 130, 140, 180, 190, 200 | an2 | 9 National Codes | `Organ_System_Supported_SCD` | — |
| OUT-PATIENT ATTENDANCE OUTCOME | OP | an1 | 5 National Codes | `Out_Patient_Attendance_Outcome_SCD` | `OP.AttendanceOutcomes` → `data_dictionary__out_patient_attendance_outcome` |
| OVERSEAS VISITOR CHARGING CATEGORY | APC 120, 130, 140, 180, 190, 200 | an1 | 8 National Codes | `Overseas_Visitor_Charging_Category_SCD` | — |
| OVERSEAS VISITOR CHARGING CATEGORY AT CDS ACTIVITY DATE | OP; APC 120, 140, 150, 160, 180, 200 | an1 | 9 National Codes | `Overseas_Visitor_Charging_Category_SCD` | — |
| PATIENT CLASSIFICATION CODE | APC 120, 130, 140, 180, 190, 200 | an1 | 6 National Codes | `Patient_Classification_SCD` | `dbo.PatientClassification` → `data_dictionary__patient_classification` |
| PATIENT ON PATIENT INITIATED OUT-PATIENT FOLLOW UP PATHWAY INDICATOR AT CDS ACTIVITY DATE | OP | an1 | 2 National Codes | `Patient_On_Patient_Initiated_Out_Patient_Follow_Up_Pathway_Indicator_SCD` | — |
| PATIENT SUBJECT TO REMOTE MONITORING INDICATOR AT CDS ACTIVITY DATE | OP | an1 | 2 National Codes | `Patient_Subject_To_Remote_Monitoring_Indicator_SCD` | — |
| PERSON MARITAL STATUS | APC 130, 140, 160, 190, 200 | an1 | 12 National Codes | `Person_Marital_Status_SCD` | `MH.MaritalStatus` → `data_dictionary__person_marital_status` |
| PERSON PHENOTYPIC SEX | APC 120, 140, 150, 160, 180, 200 | an1 | 4 National Codes | `Person_Phenotypic_Sex_Classification_SCD` | `dbo.Gender` → `data_dictionary__gender_identity_code`, `data_dictionary__person_gender_code`, `data_dictionary__person_phenotypic_sex_classification`, `data_dictionary__person_stated_gender_code` |
| PERSON STATED GENDER CODE | OP; APC 130, 140, 160, 190, 200 | an1 | 4 National Codes | `Person_Stated_Gender_Code_SCD` | `dbo.Gender` → `data_dictionary__gender_identity_code`, `data_dictionary__person_gender_code`, `data_dictionary__person_phenotypic_sex_classification`, `data_dictionary__person_stated_gender_code` |
| PRESENT ON ADMISSION INDICATOR | APC 130, 190 | an1 | 4 National Codes | `Present_On_Admission_Indicator_SCD` | — |
| PRIORITY TYPE CODE | OP | an1 | 3 National Codes | `Priority_Type_SCD` | `OP.PriorityType` → `data_dictionary__priority_type` |
| PROCEDURE SCHEME IN USE (COMMISSIONING DATA SET) | OP; APC 120, 130, 140, 180, 190, 200 | an2 | One code | — | — |
| PROFESSIONAL REGISTRATION ISSUER CODE | all | an2 | 6 National Codes | `Professional_Registration_Body_Code_SCD` | `dbo.ProfessionalRegistrationBody` → `data_dictionary__professional_registration_body_code` |
| PSYCHIATRIC PATIENT STATUS CODE | APC 130, 140, 190, 200 | an1 | 5 National Codes | `Psychiatric_Patient_Status_Code_SCD` | — |
| REFERRAL TO TREATMENT PERIOD STATUS | all | an2 | 17 National Codes | `Referral_To_Treatment_Period_Status_SCD` | `dbo.RTTPeriodStatus` → `data_dictionary__referral_to_treatment_period_status` |
| REFERRED BY FIRST CONTACT PRACTITIONER INDICATOR | OP | an1 | 3 National Codes | `Referred_By_First_Contact_Practitioner_Indicator_SCD` | — |
| REHABILITATION ASSESSMENT TEAM TYPE | OP; APC 130, 140, 190, 200 | an1 | 4 National Codes | `Rehabilitation_Assessment_Team_Type_SCD` | — |
| RESPONSIBLE CARE PROFESSIONAL INDICATOR | OP; APC 120, 130, 140, 180, 190, 200 | an1 | 2 National Codes | `Responsible_Care_Professional_Indicator_SCD` | — |
| RESUSCITATION METHOD CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 8 National Codes | `Resuscitation_Method_Code_SCD` | — |
| SERVICE TYPE REQUESTED CODE | OP | an1 | 3 National Codes | `Service_Type_Requested_SCD` | `OP.ServiceTypeRequested` → `data_dictionary__service_type_requested` |
| SOURCE OF REFERRAL FOR OUT-PATIENTS | OP | an2 | 18 National Codes | `Source_Of_Referral_For_Out_Patients_SCD` | `OP.SourceOfReferrals` → `data_dictionary__source_of_referral_for_out_patients` |
| STATUS OF PERSON CONDUCTING DELIVERY CODE | APC 120, 140, 150, 160, 180, 200 | an1 | 5 National Codes | `Status_Of_Person_Conducting_Delivery_SCD` | — |
| UCUM UNIT OF MEASUREMENT | all | max an10 | UCUM (external code system) | — | `UCUM.BaseUnit`; `UCUM.Prefix`; `UCUM.Unit` |
| WARD INTENDED AGE GROUP | APC 120, 130, 140, 180, 190, 200 | an1 | 4 National Codes | `Ward_Intended_Age_Group_SCD` | `MH.WardStayIntAgeGroup` → `data_dictionary__ward_intended_age_group`, `data_dictionary__ward_intended_age_group_for_mental_health` |
| WARD INTENDED CLINICAL CARE INTENSITY | APC 120, 130, 140, 180, 190, 200 | an2 | 18 National Codes | `Ward_Intended_Clinical_Care_Intensity_SCD` | `MH.WardStayIntClinicalCare` → `data_dictionary__ward_intended_clinical_care_intensity` |
| WARD INTENDED DAY PERIOD AVAILABILITY | APC 120, 130, 140, 180, 190, 200 | an1 | 8 National Codes | `Ward_Intended_Day_Period_Availability_SCD` | — |
| WARD INTENDED NIGHT PERIOD AVAILABILITY | APC 120, 130, 140, 180, 190, 200 | an1 | 8 National Codes | `Ward_Intended_Night_Period_Availability_SCD` | — |
| WARD INTENDED SEX OF PATIENTS | APC 120, 130, 140, 180, 190, 200 | an1 | 3 National Codes | `Ward_Intended_Sex_Of_Patients_SCD` | — |
| WARD SECURITY LEVEL | APC 120, 130, 140, 180, 190, 200 | an1 | 4 National Codes | `Ward_Security_Level_SCD` | `MH.WardStaySecurity` → `data_dictionary__ward_security_level` |
| WITHHELD IDENTITY REASON | all | an2 | 5 National Codes | `Withheld_Identity_Reason_SCD` | — |
