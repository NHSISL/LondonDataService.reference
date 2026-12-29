# MHSDS, MSDS and CSDS coded data elements

The coded data elements of the Mental Health Services Data Set (MHSDS), Maternity Services Data Set
(MSDS) and Community Services Data Set (CSDS), from the NHS Data Dictionary data set pages
(Dec 2026; the pages carry no version numbers). These are the submission schemas, not the output
schemas: they say which code lists a dataset's codes come from. Only elements with a code list of
two or more National Codes are listed: 116 carried by MHSDS, 64 by MSDS and 70 by CSDS
(218 elements in all).

"UKHFD table" is the `Data_Dictionary` table that holds the element's codes
(`config/data_dictionary_elements.yml`); each is configured in `config/ukhd.yml`, with a
`data_dictionary__<table>` model.
"ETL01" is the ETL01 Dictionary table that decoded it (`data_elements` in
`config/etl01_dictionary.yml`), with the model that replaces it here. "In CDS" marks elements CDS
v6-3 also carries ([CDS v6-3 data elements](cds-v6-3.md)). "In output" names the output schemas,
as NECS publishes them, with a column the element describes (`outputs`, from the store's extended
properties, Dec 2026).

MHSDS, MSDS and CSDS are active (owner, Dec 2026). Where UKHFD renamed an element's table, its
note says so (`Data_Dictionary_Table_Name_Changes`).

| Data element | Data sets | In CDS | In output | UKHFD table | ETL01 → model |
|---|---|---|---|---|---|
| ABNORMALITY DETECTED INDICATOR (DATING ULTRASOUND SCAN) | MSDS |  | MSDS | `Abnormality_Detected_Indicator_SCD` | — |
| ACCOMMODATION STATUS CODE | CSDS |  | MHSDS, CSDS | `Accommodation_Type_SCD` | `MH.AccommodationStatus` → `data_dictionary__accommodation_type` |
| ACCOMMODATION TYPE | MHSDS |  | MHSDS | `Accommodation_Type_SCD` | `MH.AccommodationStatus` → `data_dictionary__accommodation_type` |
| ACTIVITY LOCATION TYPE CODE | MHSDS, MSDS, CSDS | yes | SUS APC, SUS OP, MHSDS, MSDS, CSDS | `Activity_Location_Type_Code_SCD` | `dbo.ActivityLocationType` → `data_dictionary__activity_location_type_code` |
| ADMINISTRATIVE CATEGORY CODE | MHSDS, MSDS, CSDS | yes | SUS OP, MHSDS, MSDS, CSDS | `Administrative_Category_Code_SCD` | `dbo.AdminCategories` → `data_dictionary__administrative_category_code` |
| ADMISSION METHOD CODE (HOSPITAL PROVIDER SPELL) | MSDS |  | SUS APC, MHSDS, MSDS | `Method_Of_Admission_SCD` | — |
| ADMISSION METHOD CODE (MOTHER LABOUR AND DELIVERY HOSPITAL PROVIDER SPELL) | MSDS |  | MSDS | `Method_Of_Admission_SCD` | — |
| ADMISSION SOURCE (MENTAL HEALTH HOSPITAL PROVIDER SPELL) | MHSDS |  | MHSDS | `Admission_Source_SCD` | — |
| ATTENDANCE STATUS | MHSDS, CSDS | yes | CSDS | `Attendance_Status_SCD` | `MH.AttendedIndicator` → `data_dictionary__attendance_status`; `OP.DNAIndicators` → `data_dictionary__attendance_status` |
| ATTENDED OR DID NOT ATTEND CODE | MSDS |  | SUS OP, MHSDS, MSDS, CSDS | `Attended_Or_Did_Not_Attend_SCD` | — |
| BABY FIRST FEED BREAST MILK INDICATION CODE | MSDS |  | MSDS | `Baby_First_Feed_Breast_Milk_Indication_Code_SCD` | — |
| BREASTFEEDING STATUS | CSDS |  | CSDS | `Breastfeeding_Status_SCD` | — |
| CARE CONTACT CANCELLATION REASON | MHSDS, MSDS, CSDS |  | MHSDS, MSDS, CSDS | `Care_Contact_Cancellation_Reason_SCD` | — |
| CARE CONTACT PATIENT THERAPY MODE | MHSDS |  | MHSDS | `Care_Contact_Patient_Therapy_Mode_SCD` | — |
| CARE CONTACT SUBJECT | MHSDS, MSDS, CSDS |  | MHSDS, MSDS, CSDS | `Care_Contact_Subject_SCD` | `MH.HCPContactSubject` → `data_dictionary__care_contact_subject` |
| CARE PLAN CONTENT AGREED BY | MHSDS, CSDS |  | MHSDS, CSDS | `Care_Plan_Content_Agreed_By_SCD` | — |
| CARE PLAN TYPE (COMMUNITY CARE) | CSDS |  | CSDS | `Care_Plan_Type_For_Community_Care_SCD` | — |
| CARE PLAN TYPE (MENTAL HEALTH) | MHSDS |  | MHSDS | `Care_Plan_Type_For_Mental_Health_SCD` | — |
| CARE PROFESSIONAL (JOB ROLE CODE) | MHSDS, MSDS, CSDS |  | MHSDS, MSDS, CSDS | `Job_Role_Code_SCD` | `MH.StaffJobRole` → `data_dictionary__job_role_code` |
| CARE PROFESSIONAL SERVICE OR TEAM TYPE ASSOCIATION (MENTAL HEALTH) | MHSDS |  | MHSDS | `Service_Or_Team_Type_For_Mental_Health_SCD` | — |
| CARE PROFESSIONAL STAFF GROUP (COMMUNITY CARE) | CSDS |  | CSDS | `Care_Professional_Staff_Group_For_Community_Care_SCD` | — |
| CARE PROFESSIONAL STAFF GROUP (MATERNITY) | MSDS |  | MSDS | `Care_Professional_Staff_Group_For_Maternity_SCD` | — |
| CARE PROFESSIONAL STAFF GROUP (MENTAL HEALTH) | MHSDS |  | MHSDS | `Care_Professional_Staff_Group_For_Mental_Health_SCD` | — |
| CARE PROFESSIONAL TYPE (PREGNANCY FIRST CONTACT) | MSDS |  | MSDS | `Care_Professional_Type_For_Pregnancy_First_Contact_SCD` | — |
| CHILD PROTECTION PLAN INDICATION CODE | MHSDS |  | MHSDS | `Child_Protection_Plan_Indication_Code_SCD` | — |
| CHILD PROTECTION PLAN REASON CODE | CSDS |  | CSDS | `Child_Protection_Plan_Reason_Code_SCD` | — |
| CHILDHOOD IMMUNISATION TYPE (CHILDREN AND YOUNG PEOPLE'S HEALTH SERVICES) | CSDS |  | CSDS | `Childhood_Immunisation_Type_SCD` | — |
| CLINICAL RESPONSE PRIORITY TYPE | MHSDS |  | MHSDS | `Clinical_Response_Priority_Type_SCD` | — |
| COMMUNITY CARE ACTIVITY TYPE | CSDS |  | CSDS | `Community_Care_Activity_Type_SCD` | — |
| COMMUNITY PERINATAL MENTAL HEALTH PARTNER ASSESSMENT OFFER INDICATOR | MHSDS |  | MHSDS | `Community_Perinatal_Mental_Health_Partner_Assessment_Offer_Indicator_SCD` | — |
| COMMUNITY TREATMENT ORDER END REASON | MHSDS |  | MHSDS | `Community_Treatment_Order_End_Reason_SCD` | — |
| COMPLEX SOCIAL FACTORS INDICATOR (AT ANTENATAL BOOKING) | MSDS |  | MSDS | `Complex_Social_Factors_Indicator_SCD` | — |
| CONSTANT SUPERVISION AND CARE REQUIRED DUE TO DISABILITY INDICATOR | MHSDS, CSDS |  | MHSDS, CSDS | `Constant_Supervision_And_Care_Required_Due_To_Disability_Indicator_SCD` | — |
| CONSULTATION MECHANISM (COMMUNITY CARE) | CSDS |  | CSDS | `Consultation_Mechanism_SCD` | — |
| CONSULTATION MECHANISM (MENTAL HEALTH) | MHSDS |  | MHSDS | `Consultation_Mechanism_SCD` | `MH.HCPConsultationMedium` → `data_dictionary__consultation_mechanism` |
| CONSULTATION MEDIUM USED | MSDS |  | SUS OP, MHSDS, MSDS, CSDS | `Consultation_Mechanism_SCD` | `MH.HCPConsultationMedium` → `data_dictionary__consultation_mechanism` |
| CONSULTATION TYPE | MHSDS, MSDS, CSDS | yes | MHSDS, MSDS, CSDS | `Consultation_Type_SCD` | — |
| CONTINUITY OF CARER PATHWAY INDICATOR | MSDS |  | MSDS | `Continuity_Of_Carer_Pathway_Indicator_SCD` | — |
| DEATH LOCATION TYPE CODE (ACTUAL) | CSDS |  | CSDS | `Death_Location_Type_Code_SCD` | — |
| DEATH LOCATION TYPE CODE (PREFERRED) | CSDS |  | CSDS | `Death_Location_Type_Code_SCD` | — |
| DEATH NOT AT PREFERRED LOCATION REASON | CSDS |  | CSDS | `Death_Not_At_Preferred_Location_Reason_SCD` | — |
| DELIVERED IN WATER INDICATOR | MSDS |  | MSDS | `Delivered_In_Water_Indicator_SCD` | — |
| DELIVERY METHOD CODE | MSDS | yes | SUS APC, MSDS | `Delivery_Method_Code_SCD` | — |
| DESTINATION OF DISCHARGE (HOSPITAL PROVIDER SPELL) | MHSDS | yes | MHSDS | `Destination_Of_Discharge_SCD` | `IP.DischargeDestination` → `data_dictionary__destination_of_discharge` |
| DIAGNOSIS SCHEME IN USE | MSDS |  | MSDS | `Diagnosis_Scheme_In_Use_SCD` | — |
| DIAGNOSIS SCHEME IN USE (COMMUNITY CARE) | CSDS |  | CSDS | `Diagnosis_Scheme_In_Use_SCD` | — |
| DIAGNOSIS SCHEME IN USE (MENTAL HEALTH) | MHSDS |  | MHSDS | `Diagnosis_Scheme_In_Use_SCD` | — |
| DISABILITY CODE | MHSDS, CSDS |  | MHSDS, CSDS | `Disability_Code_SCD` | — |
| DISABILITY IMPACT PERCEPTION | MHSDS, CSDS |  | MHSDS, CSDS | `Disability_Impact_Perception_SCD` | — |
| DISABILITY INDICATOR (AT ANTENATAL BOOKING) | MSDS |  | MSDS | `Disability_Indicator_SCD` | — |
| DISCHARGE DESTINATION CODE (HOSPITAL PROVIDER SPELL) | MSDS |  | SUS APC, MHSDS, MSDS | `Destination_Of_Discharge_SCD` | — |
| DISCHARGE DESTINATION CODE (MOTHER POST DELIVERY HOSPITAL PROVIDER SPELL) | MSDS |  | MSDS | `Destination_Of_Discharge_SCD` | — |
| DISCHARGE METHOD CODE (HOSPITAL PROVIDER SPELL) | MSDS |  | SUS APC, MHSDS, MSDS | `Method_Of_Discharge_SCD` | — |
| DISCHARGE METHOD CODE (MOTHER POST DELIVERY HOSPITAL PROVIDER SPELL) | MSDS |  | MSDS | `Method_Of_Discharge_SCD` | — |
| DISCHARGE PLAN CONTENT AGREED BY | MHSDS |  | MHSDS | `Discharge_Plan_Content_Agreed_By_SCD` | — |
| EDUCATIONAL ASSESSMENT OUTCOME | MHSDS, CSDS |  | MHSDS, CSDS | `Educational_Assessment_Outcome_SCD` | — |
| EMED3 FIT NOTE FOLLOW UP ASSESSMENT REQUIRED INDICATOR | MHSDS | yes | MHSDS | `Emed3_Fit_Note_Follow_Up_Assessment_Required_Indicator_SCD` | — |
| EMED3 FIT NOTE ISSUER | MHSDS | yes | MHSDS | `Emed3_Fit_Note_Issuer_SCD` | — |
| EMPLOYMENT STATUS | MHSDS, CSDS |  | MHSDS, CSDS | `Employment_Status_SCD` | `MH.EmploymentStatus` → `data_dictionary__employment_status` |
| EMPLOYMENT STATUS (MOTHER AT ANTENATAL BOOKING) | MSDS |  | MSDS | `Employment_Status_SCD` | — |
| EMPLOYMENT STATUS (PARTNER AT ANTENATAL BOOKING) | MSDS |  | MSDS | `Employment_Status_SCD` | — |
| ESCORTED MENTAL HEALTH LEAVE OF ABSENCE INDICATOR | MHSDS |  | MHSDS | `Escorted_Mental_Health_Leave_Of_Absence_Indicator_SCD` | — |
| ETHNIC CATEGORY | MHSDS, CSDS | yes | MHSDS, CSDS | `Ethnic_Category_Code_2001_SCD` | `dbo.Ethnicity` → `data_dictionary__ethnic_category_code_2001`; `dbo.Ethnicity2` → `data_dictionary__ethnic_category_code_2001`; `dbo.EthnicityCode` → `data_dictionary__ethnic_category_code_2001` |
| ETHNIC CATEGORY (BABY) | MSDS |  | MSDS | `Ethnic_Category_Code_2001_SCD` | `dbo.Ethnicity` → `data_dictionary__ethnic_category_code_2001`; `dbo.Ethnicity2` → `data_dictionary__ethnic_category_code_2001`; `dbo.EthnicityCode` → `data_dictionary__ethnic_category_code_2001` |
| ETHNIC CATEGORY (MOTHER) | MSDS |  | MSDS | `Ethnic_Category_Code_2001_SCD` | `dbo.Ethnicity` → `data_dictionary__ethnic_category_code_2001`; `dbo.Ethnicity2` → `data_dictionary__ethnic_category_code_2001`; `dbo.EthnicityCode` → `data_dictionary__ethnic_category_code_2001` |
| EX-BRITISH ARMED FORCES INDICATOR | MHSDS |  | MHSDS | `Ex_British_Armed_Forces_Indicator_SCD` | — |
| FAMILY INVOLVED IN CARE PLAN INDICATOR | MHSDS |  | MHSDS | `Family_Involved_In_Care_Plan_Indicator_SCD` | — |
| FAMILY NOT INVOLVED IN CARE PLAN REASON | MHSDS |  | MHSDS | `Family_Not_Involved_In_Care_Plan_Reason_SCD` | — |
| FINDING SCHEME IN USE | MSDS |  | MSDS | `Finding_Scheme_In_Use_SCD` | — |
| FINDING SCHEME IN USE (COMMUNITY CARE) | CSDS |  | CSDS | `Finding_Scheme_In_Use_SCD` | — |
| FINDING SCHEME IN USE (MENTAL HEALTH) | MHSDS |  | MHSDS | `Finding_Scheme_In_Use_SCD` | — |
| FOLIC ACID SUPPLEMENT STATUS (AT ANTENATAL BOOKING) | MSDS |  | MSDS | `Folic_Acid_Supplement_Status_SCD` | — |
| GENDER IDENTITY CODE | MHSDS |  | MHSDS | `Gender_Identity_Code_SCD` | `dbo.Gender` → `data_dictionary__gender_identity_code`, `data_dictionary__person_gender_code`, `data_dictionary__person_phenotypic_sex_classification`, `data_dictionary__person_stated_gender_code` |
| GENDER IDENTITY SAME AT BIRTH INDICATOR | MHSDS |  | MHSDS | `Gender_Identity_Same_At_Birth_Indicator_SCD` | — |
| GROUP SESSION TYPE (COMMUNITY CARE) | CSDS |  | CSDS | `Group_Session_Type_For_Community_Care_SCD` | — |
| GROUP SESSION TYPE (MENTAL HEALTH) | MHSDS |  | MHSDS | `Group_Session_Type_For_Mental_Health_SCD` | — |
| GROUP THERAPY INDICATOR | MSDS, CSDS |  | MHSDS, MSDS, CSDS | `Group_Therapy_Indicator_SCD` | — |
| INDEPENDENT MENTAL CAPACITY ADVOCATE ASSIGNED INDICATOR | MHSDS |  | — | `Independent_Mental_Capacity_Advocate_Assigned_Indicator_SCD` | — |
| INDEPENDENT MENTAL CAPACITY ADVOCATE REQUIRED INDICATOR | MHSDS |  | — | `Independent_Mental_Capacity_Advocate_Required_Indicator_SCD` | — |
| INDEPENDENT MENTAL HEALTH ADVOCATE ASSIGNED INDICATOR | MHSDS |  | — | `Independent_Mental_Health_Advocate_Assigned_Indicator_SCD` | — |
| INDEPENDENT MENTAL HEALTH ADVOCATE REQUIRED INDICATOR | MHSDS |  | — | `Independent_Mental_Health_Advocate_Required_Indicator_SCD` | — |
| INDIRECT ACTIVITY PERSON CONSULTED TYPE | MHSDS |  | — | `Indirect_Activity_Person_Consulted_Type_SCD` | — |
| INFANT PHYSICAL EXAMINATION RESULT (EYES) | CSDS |  | CSDS | `Investigation_Examination_Result_SCD` | — |
| INFANT PHYSICAL EXAMINATION RESULT (HEART) | CSDS |  | CSDS | `Investigation_Examination_Result_SCD` | — |
| INFANT PHYSICAL EXAMINATION RESULT (HIPS) | CSDS |  | CSDS | `Investigation_Examination_Result_SCD` | — |
| INFANT PHYSICAL EXAMINATION RESULT (TESTES) | CSDS |  | CSDS | `Investigation_Examination_Result_SCD` | — |
| INTERPRETER PRESENT AT CARE CONTACT INDICATION CODE | MHSDS |  | — | `Interpreter_Present_At_Care_Contact_Indication_Code_SCD` | — |
| LABOUR OR DELIVERY ONSET METHOD CODE | MSDS | yes | SUS APC, MSDS | `Labour_Or_Delivery_Onset_Method_SCD` | — |
| LATE ANTENATAL BOOKING APPOINTMENT REASON | MSDS |  | MSDS | `Late_Antenatal_Booking_Appointment_Reason_SCD` | — |
| LOCKED WARD INDICATOR | MHSDS |  | MHSDS | `Locked_Ward_Indicator_SCD` | — |
| LOOKED AFTER CHILD INDICATOR | MHSDS, CSDS |  | MHSDS, CSDS | `Looked_After_Child_Indicator_SCD` | — |
| LOOKED AFTER CHILD LEGAL STATUS | MHSDS |  | MHSDS | `Looked_After_Child_Legal_Status_SCD` | — |
| MAIN SPECIALTY CODE (MENTAL HEALTH) | MHSDS |  | MHSDS | `Main_Specialty_Code_SCD` | `MH.StaffMainSpecialty` → `data_dictionary__main_specialty_code` |
| MATERNAL CRITICAL INCIDENT INDICATOR | MSDS |  | MSDS | `Maternal_Critical_Incident_Indicator_SCD` | — |
| MATERNITY CARE PLAN TYPE | MSDS |  | MSDS | `Maternity_Care_Plan_Type_SCD` | — |
| MATERNITY CARE SETTING (ACTUAL PLACE OF BIRTH) | MSDS |  | MSDS | `Maternity_Care_Setting_SCD` | — |
| MATERNITY CARE SETTING (AT START OF INTRAPARTUM CARE) | MSDS |  | MSDS | `Maternity_Care_Setting_SCD` | — |
| MATERNITY CARE SETTING (OF PLANNED DELIVERY) | MSDS |  | MSDS | `Maternity_Care_Setting_SCD` | — |
| MATERNITY COMPLICATING DIAGNOSIS INDICATOR | MSDS |  | MSDS | `Maternity_Complicating_Diagnosis_Indicator_SCD` | — |
| MATERNITY PERSONALISED CARE PLAN INDICATOR | MSDS |  | MSDS | `Maternity_Personalised_Care_Plan_Indicator_SCD` | — |
| MENTAL HEALTH ABSENCE WITHOUT LEAVE END REASON | MHSDS |  | MHSDS | `Mental_Health_Absence_Without_Leave_End_Reason_SCD` | — |
| MENTAL HEALTH ABSOLUTE DISCHARGE RESPONSIBILITY | MHSDS |  | MHSDS | `Mental_Health_Absolute_Discharge_Responsibility_SCD` | — |
| MENTAL HEALTH ACT 2007 MENTAL CATEGORY | MHSDS |  | MHSDS | `Mental_Health_Act_2007_Mental_Category_SCD` | `MH.MentalCategory` → `data_dictionary__mental_health_act_2007_mental_category` |
| MENTAL HEALTH ACT LEGAL STATUS CLASSIFICATION ASSIGNMENT PERIOD END REASON | MHSDS |  | MHSDS | `Mental_Health_Act_Legal_Status_Classification_Assignment_Period_End_Reason_SCD` | — |
| MENTAL HEALTH ACT LEGAL STATUS CLASSIFICATION ASSIGNMENT PERIOD START REASON | MHSDS |  | MHSDS | `Mental_Health_Act_Legal_Status_Classification_Assignment_Period_Start_Reason_SCD` | — |
| MENTAL HEALTH ACT LEGAL STATUS CLASSIFICATION CODE | MHSDS |  | MHSDS | `Mental_Health_Act_Legal_Status_Classification_Code_SCD` | `MH.LegalStatus` → `data_dictionary__mental_health_act_legal_status_classification_code` |
| MENTAL HEALTH ADMITTED PATIENT CLASSIFICATION TYPE | MHSDS |  | — | `Mental_Health_Admitted_Patient_Classification_Type_SCD` | — |
| MENTAL HEALTH CLINICALLY READY FOR DISCHARGE PERIOD ATTRIBUTABLE TO INDICATION CODE | MHSDS |  | MHSDS | `Mental_Health_Clinically_Ready_For_Discharge_Period_Attributable_To_Indication_Code_SCD` | — |
| MENTAL HEALTH CLINICALLY READY FOR DISCHARGE PERIOD DELAY REASON | MHSDS |  | MHSDS | `Mental_Health_Clinically_Ready_For_Discharge_Period_Delay_Reason_SCD` | `MH.DelayedDischargeReason` → `data_dictionary__mental_health_clinically_ready_for_discharge_period_delay_reason`, `data_dictionary__mental_health_delayed_discharge_reason` |
| MENTAL HEALTH CONDITIONAL DISCHARGE END REASON | MHSDS |  | MHSDS | `Mental_Health_Conditional_Discharge_End_Reason_SCD` | — |
| MENTAL HEALTH DROP IN CONTACT OUTCOME | MHSDS |  | MHSDS | `Mental_Health_Drop_In_Contact_Outcome_SCD` | — |
| MENTAL HEALTH DROP IN CONTACT SERVICE TYPE | MHSDS |  | MHSDS | `Service_Or_Team_Type_For_Mental_Health_SCD` | — |
| MENTAL HEALTH LEAVE OF ABSENCE END REASON | MHSDS |  | MHSDS | `Mental_Health_Leave_Of_Absence_End_Reason_SCD` | — |
| MENTAL HEALTH PREDICTION AND DETECTION INDICATOR (AT ANTENATAL BOOKING) | MSDS |  | MSDS | `Mental_Health_Prediction_And_Detection_Indicator_SCD` | — |
| MENTAL HEALTH SERVICE OR TEAM INTENDED PATIENT AGE GROUP | MHSDS |  | MHSDS | `Mental_Health_Service_Or_Team_Intended_Patient_Age_Group_SCD` | — |
| METHOD OF ADMISSION (MENTAL HEALTH HOSPITAL PROVIDER SPELL) | MHSDS |  | MHSDS | `Method_Of_Admission_SCD` | — |
| METHOD OF DISCHARGE (MENTAL HEALTH HOSPITAL PROVIDER SPELL) | MHSDS |  | MHSDS | `Method_Of_Discharge_SCD` | — |
| METHOD OF ESTIMATED DATE OF DELIVERY (AGREED) | MSDS |  | MSDS | `Method_Of_Estimated_Date_Of_Delivery_SCD` | — |
| NEONATAL CRITICAL CARE ADMISSION INDICATOR | MSDS |  | MSDS | `Neonatal_Critical_Care_Admission_Indicator_SCD` | — |
| NEONATAL CRITICAL INCIDENT INDICATOR | MSDS |  | MSDS | `Neonatal_Critical_Incident_Indicator_SCD` | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (CONGENITAL HYPOTHYROIDISM) | CSDS |  | CSDS | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (CYSTIC FIBROSIS) | CSDS |  | CSDS | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (GLUTARIC ACIDURIA TYPE 1) | CSDS |  | CSDS | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (HOMOCYSTINURIA) | CSDS |  | CSDS | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (ISOVALERIC ACIDURIA) | CSDS |  | CSDS | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (MAPLE SYRUP URINE DISEASE) | CSDS |  | CSDS | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (MEDIUM CHAIN ACYL-COA DEHYDROGENASE DEFICIENCY) | CSDS |  | CSDS | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (PHENYLKETONURIA) | CSDS |  | CSDS | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (SICKLE CELL DISEASE) | CSDS |  | CSDS | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` | — |
| NEWBORN HEARING AUDIOLOGY OUTCOME | CSDS |  | CSDS | `Newborn_Hearing_Audiology_Outcome_SCD` | — |
| NEWBORN HEARING SCREENING OUTCOME | CSDS |  | CSDS | `Newborn_Hearing_Screening_Outcome_SCD` | — |
| NHS NUMBER STATUS INDICATOR CODE | CSDS | yes | SUS APC, SUS OP, CSDS | `NHS_Number_Status_Indicator_Code_SCD` | — |
| NHS NUMBER STATUS INDICATOR CODE (BABY) | MSDS | yes | SUS APC, MSDS | `NHS_Number_Status_Indicator_Code_SCD` | — |
| NHS NUMBER STATUS INDICATOR CODE (MENTAL HEALTH AND MATERNITY) | MHSDS |  | MHSDS | `NHS_Number_Status_Indicator_Code_SCD` | — |
| NHS NUMBER STATUS INDICATOR CODE (MOTHER) | MSDS, CSDS | yes | SUS APC, MSDS, CSDS | `NHS_Number_Status_Indicator_Code_SCD` | — |
| OBSERVATION SCHEME IN USE | MSDS |  | MSDS | `Observation_Scheme_In_Use_SCD` | — |
| OBSERVATION SCHEME IN USE (COMMUNITY CARE) | CSDS |  | CSDS | `Observation_Scheme_In_Use_SCD` | — |
| OFFENCE HISTORY INDICATION CODE | MHSDS |  | MHSDS | `Offence_History_Indication_Code_SCD` | — |
| OFFER STATUS (DATING ULTRASOUND SCAN) | MSDS |  | MSDS | `Offer_Status_Dating_Ultrasound_Scan_SCD` | — |
| ONWARD REFERRAL REASON (COMMUNITY CARE) | CSDS |  | CSDS | `Onward_Referral_Reason_SCD` | — |
| ONWARD REFERRAL REASON (MENTAL HEALTH SERVICES DATA SET) | MHSDS |  | MHSDS | `Onward_Referral_Reason_SCD` | — |
| OTHER PERSON IN ATTENDANCE AT CARE CONTACT | MHSDS |  | MHSDS | `Other_Person_In_Attendance_At_Care_Contact_SCD` | — |
| OTHER REASON FOR REFERRAL (COMMUNITY CARE) | CSDS |  | CSDS | `Reason_For_Referral_To_Community_Care_SCD` | — |
| OTHER REASON FOR REFERRAL (MENTAL HEALTH) | MHSDS |  | MHSDS | `Reason_For_Referral_To_Mental_Health_SCD` | — |
| OVERSEAS VISITOR CHARGING CATEGORY | MHSDS, MSDS, CSDS | yes | MHSDS, MSDS, CSDS | `Overseas_Visitor_Charging_Category_SCD` | — |
| PARENTAL RESPONSIBILITIES INDICATOR | MHSDS |  | MHSDS | `Parental_Responsibilities_Indicator_SCD` | — |
| PATIENT CLASSIFICATION CODE | MSDS | yes | SUS APC, MSDS | `Patient_Classification_SCD` | `dbo.PatientClassification` → `data_dictionary__patient_classification` |
| PATIENT DIAGNOSIS STATUS (AUTISM) | MHSDS |  | — | `Patient_Diagnosis_Status_For_Autism_SCD` | — |
| PATIENT DIAGNOSIS STATUS (LEARNING DISABILITY) | MHSDS |  | — | `Patient_Diagnosis_Status_For_Learning_Disability_SCD` | — |
| PATIENT PRIMARY EMPLOYMENT CONTRACT TYPE (MENTAL HEALTH) | MHSDS |  | — | `Patient_Primary_Employment_Contract_Type_For_Mental_Health_SCD` | — |
| PATIENT SELF-DIRECTED DIGITAL INTERVENTION MECHANISM (PRIMARY) | MHSDS |  | MHSDS | `Patient_Self_Directed_Digital_Intervention_Mechanism_SCD` | — |
| PERSON AT RISK OF UNEXPECTED DEATH INDICATOR | CSDS |  | CSDS | `Person_At_Risk_Of_Unexpected_Death_Indicator_SCD` | — |
| PERSON MARITAL STATUS | MHSDS | yes | MHSDS | `Person_Marital_Status_SCD` | `MH.MaritalStatus` → `data_dictionary__person_marital_status` |
| PERSON PHENOTYPIC SEX | MSDS | yes | MSDS | `Person_Phenotypic_Sex_Classification_SCD` | `dbo.Gender` → `data_dictionary__gender_identity_code`, `data_dictionary__person_gender_code`, `data_dictionary__person_phenotypic_sex_classification`, `data_dictionary__person_stated_gender_code` |
| PERSON RELATIONSHIP (MAIN CARER) | CSDS |  | CSDS | `Relationship_To_Person_For_Community_SCD` | — |
| PERSON STATED GENDER CODE | MHSDS, CSDS | yes | MHSDS, CSDS | `Person_Stated_Gender_Code_SCD` | `dbo.Gender` → `data_dictionary__gender_identity_code`, `data_dictionary__person_gender_code`, `data_dictionary__person_phenotypic_sex_classification`, `data_dictionary__person_stated_gender_code` |
| PLACE OF SAFETY INDICATOR | MHSDS |  | MHSDS | `Place_Of_Safety_Indicator_SCD` | — |
| PLANNED CARE CONTACT INDICATOR | MHSDS |  | MHSDS | `Planned_Care_Contact_Indicator_SCD` | — |
| PLANNED DELIVERY SETTING CHANGE REASON (ANTENATAL) | MSDS |  | MSDS | `Planned_Delivery_Setting_Change_Reason_SCD` | — |
| PLANNED DELIVERY SETTING CHANGE REASON (LABOUR) | MSDS |  | MSDS | `Planned_Delivery_Setting_Change_Reason_SCD` | — |
| PLANNED DESTINATION OF DISCHARGE (HOSPITAL PROVIDER SPELL) | MHSDS |  | MHSDS | `Planned_Destination_Of_Discharge_SCD` | — |
| POLICE RESTRAINT OR FORCE USED INDICATOR | MHSDS |  | MHSDS | `Police_Restraint_Or_Force_Used_Indicator_SCD` | — |
| PREFERRED DEATH LOCATION DISCUSSED INDICATOR | CSDS |  | CSDS | `Preferred_Death_Location_Discussed_Indicator_SCD` | — |
| PREGNANCY OUTCOME | MSDS |  | MSDS | `Pregnancy_Outcome_SCD` | — |
| PRESENTATION OF FETUS AT ONSET OF LABOUR OR DELIVERY | MSDS |  | MSDS | `Presentation_Of_Fetus_SCD` | — |
| PRESENTING COMPLAINT CODING SIGNIFICANCE | MHSDS |  | MHSDS | `Presenting_Complaint_Coding_Significance_SCD` | — |
| PRIMARY DISCHARGE REASON (MOTHER MATERNITY SERVICES) | MSDS |  | MSDS | `Discharge_Reason_For_Mother_Maternity_Services_SCD` | — |
| PRIMARY REASON FOR REFERRAL (COMMUNITY CARE) | CSDS |  | CSDS | `Reason_For_Referral_To_Community_Care_SCD` | — |
| PRIMARY REASON FOR REFERRAL (MENTAL HEALTH) | MHSDS |  | MHSDS | `Reason_For_Referral_To_Mental_Health_SCD` | — |
| PRIORITY TYPE CODE | CSDS | yes | SUS OP, CSDS | `Priority_Type_SCD` | `OP.PriorityType` → `data_dictionary__priority_type` |
| PROCEDURE SCHEME IN USE | MSDS |  | MSDS | `Procedure_Scheme_In_Use_SCD` | — |
| PROCEDURE SCHEME IN USE (COMMUNITY CARE) | CSDS |  | CSDS | `Procedure_Scheme_In_Use_SCD` | — |
| PROFESSIONAL REGISTRATION BODY CODE | MHSDS, MSDS, CSDS |  | MHSDS, MSDS, CSDS | `Professional_Registration_Body_Code_SCD` | `dbo.ProfessionalRegistrationBody` → `data_dictionary__professional_registration_body_code` |
| REASON FOR OUT OF AREA REFERRAL (ADULT ACUTE MENTAL HEALTH) | MHSDS |  | MHSDS | `Reason_For_Out_Of_Area_Referral_For_Adult_Acute_Mental_Health_SCD` | — |
| REASON PATIENT DOES NOT HAVE INDEPENDENT MENTAL CAPACITY ADVOCATE | MHSDS |  | MHSDS | `Reason_Patient_Does_Not_Have_Independent_Mental_Capacity_Advocate_SCD` | — |
| REASON PATIENT DOES NOT HAVE INDEPENDENT MENTAL HEALTH ADVOCATE | MHSDS |  | MHSDS | `Reason_Patient_Does_Not_Have_Independent_Mental_Health_Advocate_SCD` | — |
| REASONABLE ADJUSTMENT MADE INDICATOR | MHSDS |  | MHSDS | `Reasonable_Adjustment_Made_Indicator_SCD` | — |
| REASONABLE ADJUSTMENT REQUIRED INDICATOR | MHSDS |  | MHSDS | `Reasonable_Adjustment_Required_Indicator_SCD` | — |
| REFERRAL CLOSURE REASON | MHSDS, CSDS |  | MHSDS, CSDS | `Referral_Closure_Reason_SCD` | `MH.ReferralEndReason` → `data_dictionary__referral_closure_reason` |
| REFERRAL REJECTION REASON | MHSDS, CSDS |  | MHSDS, CSDS | `Referral_Rejection_Reason_SCD` | — |
| REFERRAL TO TREATMENT PERIOD STATUS | MHSDS, CSDS | yes | SUS APC, SUS OP, MHSDS, CSDS | `Referral_To_Treatment_Period_Status_SCD` | `dbo.RTTPeriodStatus` → `data_dictionary__referral_to_treatment_period_status` |
| REFERRED OUT OF AREA REASON (ADULT ACUTE MENTAL HEALTH) | MHSDS |  | MHSDS | `Referred_Out_Of_Area_Reason_For_Adult_Acute_Mental_Health_SCD` | — |
| REFERRING CARE PROFESSIONAL STAFF GROUP (COMMUNITY CARE) | CSDS |  | CSDS | `Referring_Care_Professional_Staff_Group_For_Community_Care_SCD` | — |
| REFERRING CARE PROFESSIONAL TYPE (MENTAL HEALTH) | MHSDS |  | — | `Referring_Care_Professional_Type_Mental_Health_SCD` | — |
| RESTRICTIVE INTERVENTION POST-INCIDENT REVIEW HELD INDICATOR (CARE PERSONNEL) | MHSDS |  | MHSDS | `Restrictive_Intervention_Post_Incident_Review_Held_Indicator_SCD` | — |
| RESTRICTIVE INTERVENTION POST-INCIDENT REVIEW HELD INDICATOR (PATIENT) | MHSDS |  | MHSDS | `Restrictive_Intervention_Post_Incident_Review_Held_Indicator_SCD` | — |
| RESTRICTIVE INTERVENTION POST-INCIDENT REVIEW NOT HELD REASON (PATIENT) | MHSDS |  | MHSDS | `Restrictive_Intervention_Post_Incident_Review_Not_Held_Reason_For_Patient_SCD` | — |
| RESTRICTIVE INTERVENTION REASON | MHSDS |  | MHSDS | `Restrictive_Intervention_Reason_SCD` | — |
| RESTRICTIVE INTERVENTION RESTRAINT INJURY INDICATOR (CARE PERSONNEL) | MHSDS |  | MHSDS | `Restrictive_Intervention_Restraint_Injury_Indicator_SCD` | — |
| RESTRICTIVE INTERVENTION RESTRAINT INJURY INDICATOR (OTHER PERSON) | MHSDS |  | MHSDS | `Restrictive_Intervention_Restraint_Injury_Indicator_SCD` | — |
| RESTRICTIVE INTERVENTION RESTRAINT INJURY INDICATOR (PATIENT) | MHSDS |  | MHSDS | `Restrictive_Intervention_Restraint_Injury_Indicator_SCD` | — |
| RESTRICTIVE INTERVENTION TYPE | MHSDS |  | MHSDS | `Restrictive_Intervention_Type_SCD` | — |
| SAFEGUARDING VULNERABILITY FACTORS INDICATOR | CSDS |  | CSDS | `Safeguarding_Vulnerability_Factors_Indicator_SCD` | — |
| SAFEGUARDING VULNERABILITY FACTORS TYPE | CSDS |  | CSDS | `Safeguarding_Vulnerability_Factors_Type_SCD` | — |
| SECURE CHILDRENS HOME PLACEMENT TYPE | MHSDS |  | MHSDS | `Secure_Childrens_Home_Placement_Type_SCD` | — |
| SERVICE OR TEAM TYPE (MENTAL HEALTH) | MHSDS |  | MHSDS | `Service_Or_Team_Type_For_Mental_Health_SCD` | `MH.MHClinicalTeam` → `data_dictionary__service_or_team_type_for_mental_health` |
| SERVICE OR TEAM TYPE REFERRED TO (COMMUNITY CARE) | CSDS |  | CSDS | `Service_Or_Team_Type_Referred_To_For_Community_Care_SCD` | — |
| SERVICE OR TEAM TYPE REFERRED TO (MENTAL HEALTH) | MHSDS |  | MHSDS | `Service_Or_Team_Type_For_Mental_Health_SCD` | — |
| SETTLED ACCOMMODATION INDICATOR | MHSDS |  | MHSDS | `Settled_Accommodation_Indicator_SCD` | `MH.SettledAccommodation` → `data_dictionary__settled_accommodation_indicator` |
| SITUATION SCHEME IN USE | MSDS |  | MSDS | `Situation_Scheme_In_Use_SCD` | — |
| SKIN TO SKIN CONTACT INDICATOR (WITHIN ONE HOUR) | MSDS |  | MSDS | `Skin_To_Skin_Contact_Indicator_SCD` | — |
| SOURCE OF ADMISSION CODE (HOSPITAL PROVIDER SPELL) | MSDS |  | SUS APC, MHSDS, MSDS | `Source_Of_Admission_SCD` | — |
| SOURCE OF REFERRAL FOR COMMUNITY | CSDS |  | CSDS | `Source_Of_Referral_For_Community_SCD` | — |
| SOURCE OF REFERRAL FOR MATERNITY | MSDS |  | MSDS | `Source_Of_Referral_For_Maternity_SCD` | — |
| SOURCE OF REFERRAL FOR MENTAL HEALTH SERVICES DATA SET | MHSDS |  | MHSDS | `Source_Of_Referral_For_Mental_Health_Services_Data_Set_SCD` | `MH.ReferralSource` → `data_dictionary__source_of_referral_for_mental_health_services_data_set` |
| SPECIAL EDUCATIONAL NEED TYPE | CSDS |  | CSDS | `Special_Educational_Need_Type_SCD` | — |
| SUPPORT STATUS INDICATOR (AT ANTENATAL BOOKING) | MSDS |  | MSDS | `Support_Status_Indicator_SCD` | — |
| TREATMENT FUNCTION CODE (MATERNITY) | MSDS |  | MSDS | `Treatment_Function_Code_SCD` | — |
| TREATMENT FUNCTION CODE (MENTAL HEALTH) | MHSDS |  | MHSDS | `Treatment_Function_Code_SCD` | — |
| WAITING TIME MEASUREMENT TYPE (COMMUNITY CARE) | CSDS |  | CSDS | `Waiting_Time_Measurement_Type_For_Community_Care_SCD` | — |
| WAITING TIME MEASUREMENT TYPE (MENTAL HEALTH) | MHSDS |  | MHSDS | `Waiting_Time_Measurement_Type_SCD` | — |
| WARD INTENDED AGE GROUP (MENTAL HEALTH) | MHSDS |  | MHSDS | `Ward_Intended_Age_Group_For_Mental_Health_SCD` | `MH.WardStayIntAgeGroup` → `data_dictionary__ward_intended_age_group`, `data_dictionary__ward_intended_age_group_for_mental_health` |
| WARD INTENDED CLINICAL CARE INTENSITY (MENTAL HEALTH) | MHSDS |  | MHSDS | `Ward_Intended_Clinical_Care_Intensity_SCD` | `MH.WardStayIntClinicalCare` → `data_dictionary__ward_intended_clinical_care_intensity` |
| WARD INTENDED SEX OF PATIENTS | MHSDS | yes | MHSDS | `Ward_Intended_Sex_Of_Patients_SCD` | — |
| WARD SECURITY LEVEL | MHSDS | yes | SUS APC, MHSDS | `Ward_Security_Level_SCD` | `MH.WardStaySecurity` → `data_dictionary__ward_security_level` |
| WARD SETTING TYPE (MENTAL HEALTH) | MHSDS |  | MHSDS | `Ward_Setting_Type_For_Mental_Health_SCD` | — |
| WEEKLY HOURS WORKED | MHSDS, CSDS |  | MHSDS, CSDS | `Weekly_Hours_Worked_SCD` | `MH.HoursWorked` → `data_dictionary__weekly_hours_worked` |
| YOUNG CARER INDICATOR | MHSDS |  | MHSDS | `Young_Carer_Indicator_SCD` | — |

## Output-only elements

48 coded elements are in the output schemas but in no current submission schema: older
names of current elements, retired elements whose codes older records still carry, and CDS
header fields. Their UKHFD tables are kept current even where the element is retired. Elements
with no NHS Data Dictionary page (NHSD derivations such as age bands, validity flags and pathway
levels; local codes) and identifiers (organisation, site, consultant and referrer codes) are not
listed.

| Data element | In output | UKHFD table | Note | ETL01 → model |
|---|---|---|---|---|
| ADULT MENTAL HEALTH CARE CLUSTER CODE (FINAL) | MHSDS | `Adult_Mental_Health_Care_Cluster_Code_SCD` | — | `MH.PbrCareCluster` → `data_dictionary__adult_mental_health_care_cluster_code`, `data_dictionary__forensic_mental_health_care_cluster_code` |
| ADULT MENTAL HEALTH CARE CLUSTER CODE (INITIAL) | MHSDS | `Adult_Mental_Health_Care_Cluster_Code_SCD` | Retired element | `MH.PbrCareCluster` → `data_dictionary__adult_mental_health_care_cluster_code`, `data_dictionary__forensic_mental_health_care_cluster_code` |
| ANAESTHESIA TYPE IN LABOUR AND DELIVERY | MSDS | `Anaesthesia_Type_In_Labour_And_Delivery_SCD` | Retired element | — |
| CARE PROGRAMME APPROACH REVIEW ABUSE QUESTION ASKED INDICATOR | MHSDS | `Care_Programme_Approach_Review_Abuse_Question_Asked_Indicator_SCD` | Retired element | `MH.ReviewAbuseQuestion` → `data_dictionary__care_programme_approach_review_abuse_question_asked_indicator` |
| CDS BULK REPLACEMENT GROUP CODE | SUS APC, SUS OP | `CDS_Bulk_Replacement_Group_Code_SCD` | — | — |
| CDS TYPE | SUS APC, SUS OP | `CDS_Type_SCD` | — | — |
| CDS UPDATE TYPE | SUS APC, SUS OP | `CDS_Update_Type_SCD` | — | — |
| CHILD AND ADOLESCENT MENTAL HEALTH NEEDS BASED GROUPING CODE | MHSDS | `Child_And_Adolescent_Mental_Health_Needs_Based_Grouping_Code_SCD` | Retired element | — |
| CLUSTERING TOOL ASSESSMENT CATEGORY | MHSDS | `Clustering_Tool_Assessment_Category_SCD` | Retired element | — |
| CLUSTERING TOOL ASSESSMENT REASON | MHSDS | `Clustering_Tool_Assessment_Reason_SCD` | Retired element | `MH.MHCTAssessmentReason` → `data_dictionary__clustering_tool_assessment_reason` |
| DISCHARGED TO HOSPITAL AT HOME SERVICE INDICATOR | SUS APC | `Discharged_To_Hospital_At_Home_Service_Indicator_SCD` | — | — |
| ETHNIC CATEGORY CODE | SUS APC, SUS OP | `Ethnic_Category_Code_2001_SCD` | Older name of ETHNIC CATEGORY; UKHFD discontinued Ethnic_Category_Code_SCD | `dbo.Ethnicity` → `data_dictionary__ethnic_category_code_2001`; `dbo.Ethnicity2` → `data_dictionary__ethnic_category_code_2001`; `dbo.EthnicityCode` → `data_dictionary__ethnic_category_code_2001` |
| FIVE FORENSIC PATHWAYS ASSESSMENT REASON | MHSDS | `Five_Forensic_Pathways_Assessment_Reason_SCD` | Retired element | — |
| FIVE FORENSIC PATHWAYS CODE | MHSDS | `Five_Forensic_Pathways_Code_SCD` | Retired element | — |
| FORENSIC LEARNING DISABILITIES CARE CLUSTER CODE (FINAL) | MHSDS | None | Retired element; UKHFD has no table of its codes (Q43) | `MH.PbrCareCluster` → `data_dictionary__adult_mental_health_care_cluster_code`, `data_dictionary__forensic_mental_health_care_cluster_code` |
| FORENSIC LEARNING DISABILITIES CARE CLUSTER CODE (INITIAL) | MHSDS | None | Retired element; UKHFD has no table of its codes (Q43) | `MH.PbrCareCluster` → `data_dictionary__adult_mental_health_care_cluster_code`, `data_dictionary__forensic_mental_health_care_cluster_code` |
| FORENSIC MENTAL HEALTH CARE CLUSTER CODE (FINAL) | MHSDS | `Forensic_Mental_Health_Care_Cluster_Code_SCD` | Retired element | `MH.PbrCareCluster` → `data_dictionary__adult_mental_health_care_cluster_code`, `data_dictionary__forensic_mental_health_care_cluster_code` |
| INTENDED AGE GROUP | SUS APC | `Ward_Intended_Age_Group_SCD` | Older name of WARD INTENDED AGE GROUP | `MH.WardStayIntAgeGroup` → `data_dictionary__ward_intended_age_group`, `data_dictionary__ward_intended_age_group_for_mental_health` |
| INTENDED AGE GROUP (MENTAL HEALTH) | MHSDS | `Ward_Intended_Age_Group_For_Mental_Health_SCD` | Older name of WARD INTENDED AGE GROUP (MENTAL HEALTH) | `MH.WardStayIntAgeGroup` → `data_dictionary__ward_intended_age_group`, `data_dictionary__ward_intended_age_group_for_mental_health` |
| INTENDED CLINICAL CARE INTENSITY CODE | SUS APC | `Ward_Intended_Clinical_Care_Intensity_SCD` | Older name of WARD INTENDED CLINICAL CARE INTENSITY; UKHFD discontinued Clinical_Care_Intensity_SCD | `MH.WardStayIntClinicalCare` → `data_dictionary__ward_intended_clinical_care_intensity` |
| INTENDED CLINICAL CARE INTENSITY CODE (MENTAL HEALTH) | MHSDS | `Ward_Intended_Clinical_Care_Intensity_SCD` | Older name of WARD INTENDED CLINICAL CARE INTENSITY (MENTAL HEALTH) | `MH.WardStayIntClinicalCare` → `data_dictionary__ward_intended_clinical_care_intensity` |
| LEARNING DISABILITIES CARE CLUSTER CODE (FINAL) | MHSDS | None | Retired element; UKHFD has no table of its codes (Q43) | `MH.PbrCareCluster` → `data_dictionary__adult_mental_health_care_cluster_code`, `data_dictionary__forensic_mental_health_care_cluster_code` |
| LEARNING DISABILITIES CARE CLUSTER CODE (INITIAL) | MHSDS | None | Retired element; UKHFD has no table of its codes (Q43) | `MH.PbrCareCluster` → `data_dictionary__adult_mental_health_care_cluster_code`, `data_dictionary__forensic_mental_health_care_cluster_code` |
| MAIN SPECIALTY CODE | SUS APC, SUS OP | `Main_Specialty_Code_SCD` | — | `dbo.Specialties` → `data_dictionary__main_specialty_code`, `data_dictionary__treatment_function_code` |
| MATERNAL CRITICAL INCIDENT TYPE | MSDS | `Maternal_Critical_Incident_Type_SCD` | Retired element | — |
| MEDICAL INDUCTION OF LABOUR METHOD | MSDS | None | Retired element; UKHFD has no table of its codes (Q43) | — |
| MEDICAL STAFF TYPE SEEING PATIENT | SUS OP | `Medical_Staff_Type_Seeing_Patient_SCD` | — | `OP.MedicalStaffTypeSeeingPatient` → `data_dictionary__medical_staff_type_seeing_patient` |
| MENTAL HEALTH CARE CLUSTER SUPER CLASS CODE | MHSDS | `Mental_Health_Care_Cluster_Super_Class_Code_SCD` | Retired element | `MH.PbrCareClusterSuperClass` → `data_dictionary__mental_health_care_cluster_super_class_code` |
| MENTAL HEALTH DELAYED DISCHARGE ATTRIBUTABLE TO INDICATION CODE | MHSDS | `Mental_Health_Delayed_Discharge_Attributable_To_Indication_Code_SCD` | Retired element | — |
| MENTAL HEALTH DELAYED DISCHARGE REASON | MHSDS | `Mental_Health_Delayed_Discharge_Reason_SCD` | Retired element | `MH.DelayedDischargeReason` → `data_dictionary__mental_health_clinically_ready_for_discharge_period_delay_reason`, `data_dictionary__mental_health_delayed_discharge_reason` |
| MULTI-PROFESSIONAL OR MULTI-DISCIPLINARY INDICATION CODE (PAYMENT BY RESULTS) | SUS APC, SUS OP | `Multi_Professional_Or_Multi_Disciplinary_Indication_Code_SCD` | Older name of the NATIONAL TARIFF PAYMENT SYSTEM element | — |
| OPERATION STATUS CODE | SUS APC, SUS OP | `Operation_Status_Code_SCD` | — | `dbo.OperationStatus` → `data_dictionary__operation_status_code` |
| OUTCOME OF ATTENDANCE CODE | SUS OP | `Outcome_Of_Attendance_SCD` | Older name of the element | — |
| OVERSEAS VISITOR STATUS CLASSIFICATION | SUS APC | `Overseas_Visitor_Status_Classification_SCD` | — | `dbo.OverseasVisitorStatusClassification` → `data_dictionary__overseas_visitor_status_classification` |
| OVERSEAS VISITOR STATUS CLASSIFICATION AT CDS ACTIVITY DATE | SUS APC, SUS OP | `Overseas_Visitor_Status_Classification_SCD` | — | `dbo.OverseasVisitorStatusClassification` → `data_dictionary__overseas_visitor_status_classification` |
| PERSON GENDER CODE CURRENT | SUS APC, SUS OP | `Person_Gender_Code_SCD` | — | `dbo.Gender` → `data_dictionary__gender_identity_code`, `data_dictionary__person_gender_code`, `data_dictionary__person_phenotypic_sex_classification`, `data_dictionary__person_stated_gender_code` |
| PERSON GENDER CODE CURRENT (BABY) | SUS APC | `Person_Gender_Code_SCD` | — | `dbo.Gender` → `data_dictionary__gender_identity_code`, `data_dictionary__person_gender_code`, `data_dictionary__person_phenotypic_sex_classification`, `data_dictionary__person_stated_gender_code` |
| PERSON MARITAL STATUS CODE | SUS APC | `Person_Marital_Status_SCD` | Older name of PERSON MARITAL STATUS; UKHFD discontinued Person_Marital_Status_Code_SCD | `MH.MaritalStatus` → `data_dictionary__person_marital_status` |
| PLANNED DISCHARGE DESTINATION CODE (HOSPITAL PROVIDER SPELL) | MHSDS | None | Retired element; UKHFD has no table of its codes (Q43) | — |
| SERVICE TYPE REQUESTED | SUS OP | `Service_Type_Requested_SCD` | — | `OP.ServiceTypeRequested` → `data_dictionary__service_type_requested` |
| SEX OF PATIENTS CODE | SUS APC | `Sex_Of_Patients_Code_SCD` | — | — |
| SEX OF PATIENTS CODE (MENTAL HEALTH) | MHSDS | `Sex_Of_Patients_Code_SCD` | Retired element | — |
| SMOKING STATUS | MSDS | `Smoking_Status_SCD` | Retired element | — |
| TRANSFORMING CARE CATEGORY | MHSDS | `Transforming_Care_Category_SCD` | Retired element | — |
| TRANSFORMING CARE INDICATOR | MHSDS | `Transforming_Care_Indicator_SCD` | Retired element | — |
| TREATMENT FUNCTION CODE | SUS APC, SUS OP | `Treatment_Function_Code_SCD` | — | `dbo.Specialties` → `data_dictionary__main_specialty_code`, `data_dictionary__treatment_function_code` |
| WARD DAY PERIOD AVAILABILITY CODE | SUS APC | `Ward_Day_Period_Availability_Code_SCD` | — | — |
| WARD NIGHT PERIOD AVAILABILITY CODE | SUS APC | `Ward_Night_Period_Availability_Code_SCD` | — | — |
