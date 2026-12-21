# MHSDS, MSDS and CSDS coded data elements

The coded data elements of the Mental Health Services Data Set (MHSDS), Maternity Services Data Set
(MSDS) and Community Services Data Set (CSDS), from the NHS Data Dictionary data set pages
(Dec 2026; the pages carry no version numbers). These are the submission schemas, not the output
schemas: they say which code lists a dataset's codes come from. Only elements with a code list of
two or more National Codes are listed: 116 carried by MHSDS, 64 by MSDS and 70 by CSDS
(218 elements in all).

"UKHFD table" is the `Data_Dictionary` table that holds the element's codes
(`config/data_dictionary_elements.yml`); "(to configure)" means it is not yet in `config/ukhd.yml`.
"ETL01" is the ETL01 Dictionary table that decoded it (`data_elements` in
`config/etl01_dictionary.yml`), with the model that replaces it here. "In CDS" marks elements CDS
v6-3 also carries ([CDS v6-3 data elements](cds-v6-3.md)).

MHSDS is active; whether MSDS and CSDS are is Q33. Where UKHFD's table for an element is
discontinued, its replacement is to confirm in `Data_Dictionary_Table_Name_Changes` (Q42).

| Data element | Data sets | In CDS | UKHFD table | ETL01 → model |
|---|---|---|---|---|
| ABNORMALITY DETECTED INDICATOR (DATING ULTRASOUND SCAN) | MSDS |  | `Abnormality_Detected_Indicator_SCD` (to configure) | — |
| ACCOMMODATION STATUS CODE | CSDS |  | None: UKHFD's Accommodation_Status_Code_SCD is discontinued; its replacement is to confirm in Data_Dictionary_Table_Name_Changes (Q42) | — |
| ACCOMMODATION TYPE | MHSDS |  | `Accommodation_Type_SCD` (to configure) | `MH.AccommodationStatus` |
| ACTIVITY LOCATION TYPE CODE | MHSDS, MSDS, CSDS | yes | `Activity_Location_Type_Code_SCD` | `dbo.ActivityLocationType` → `data_dictionary__activity_location_type_code` |
| ADMINISTRATIVE CATEGORY CODE | MHSDS, MSDS, CSDS | yes | `Administrative_Category_Code_SCD` (to configure) | `dbo.AdminCategories` |
| ADMISSION METHOD CODE (HOSPITAL PROVIDER SPELL) | MSDS |  | None: UKHFD's Admission_Method_SCD is discontinued, replaced by a renamed table (to confirm in Data_Dictionary_Table_Name_Changes; likely Method_Of_Admission_SCD, Q42) | — |
| ADMISSION METHOD CODE (MOTHER LABOUR AND DELIVERY HOSPITAL PROVIDER SPELL) | MSDS |  | None: UKHFD's Admission_Method_SCD is discontinued, replaced by a renamed table (to confirm in Data_Dictionary_Table_Name_Changes; likely Method_Of_Admission_SCD, Q42) | — |
| ADMISSION SOURCE (MENTAL HEALTH HOSPITAL PROVIDER SPELL) | MHSDS |  | `Admission_Source_SCD` (to configure) | — |
| ATTENDANCE STATUS | MHSDS, CSDS | yes | `Attendance_Status_SCD` (to configure) | `MH.AttendedIndicator`; `OP.DNAIndicators` |
| ATTENDED OR DID NOT ATTEND CODE | MSDS |  | `Attended_Or_Did_Not_Attend_SCD` (to configure) | — |
| BABY FIRST FEED BREAST MILK INDICATION CODE | MSDS |  | `Baby_First_Feed_Breast_Milk_Indication_Code_SCD` (to configure) | — |
| BREASTFEEDING STATUS | CSDS |  | `Breastfeeding_Status_SCD` (to configure) | — |
| CARE CONTACT CANCELLATION REASON | MHSDS, MSDS, CSDS |  | `Care_Contact_Cancellation_Reason_SCD` (to configure) | — |
| CARE CONTACT PATIENT THERAPY MODE | MHSDS |  | `Care_Contact_Patient_Therapy_Mode_SCD` (to configure) | — |
| CARE CONTACT SUBJECT | MHSDS, MSDS, CSDS |  | `Care_Contact_Subject_SCD` (to configure) | `MH.HCPContactSubject` |
| CARE PLAN CONTENT AGREED BY | MHSDS, CSDS |  | `Care_Plan_Content_Agreed_By_SCD` (to configure) | — |
| CARE PLAN TYPE (COMMUNITY CARE) | CSDS |  | `Care_Plan_Type_For_Community_Care_SCD` (to configure) | — |
| CARE PLAN TYPE (MENTAL HEALTH) | MHSDS |  | `Care_Plan_Type_For_Mental_Health_SCD` (to configure) | — |
| CARE PROFESSIONAL (JOB ROLE CODE) | MHSDS, MSDS, CSDS |  | `Job_Role_Code_SCD` (to configure) | — |
| CARE PROFESSIONAL SERVICE OR TEAM TYPE ASSOCIATION (MENTAL HEALTH) | MHSDS |  | `Service_Or_Team_Type_For_Mental_Health_SCD` (to configure) | — |
| CARE PROFESSIONAL STAFF GROUP (COMMUNITY CARE) | CSDS |  | `Care_Professional_Staff_Group_For_Community_Care_SCD` (to configure) | — |
| CARE PROFESSIONAL STAFF GROUP (MATERNITY) | MSDS |  | `Care_Professional_Staff_Group_For_Maternity_SCD` (to configure) | — |
| CARE PROFESSIONAL STAFF GROUP (MENTAL HEALTH) | MHSDS |  | `Care_Professional_Staff_Group_For_Mental_Health_SCD` (to configure) | — |
| CARE PROFESSIONAL TYPE (PREGNANCY FIRST CONTACT) | MSDS |  | `Care_Professional_Type_For_Pregnancy_First_Contact_SCD` (to configure) | — |
| CHILD PROTECTION PLAN INDICATION CODE | MHSDS |  | `Child_Protection_Plan_Indication_Code_SCD` (to configure) | — |
| CHILD PROTECTION PLAN REASON CODE | CSDS |  | `Child_Protection_Plan_Reason_Code_SCD` (to configure) | — |
| CHILDHOOD IMMUNISATION TYPE (CHILDREN AND YOUNG PEOPLE'S HEALTH SERVICES) | CSDS |  | `Childhood_Immunisation_Type_SCD` (to configure) | — |
| CLINICAL RESPONSE PRIORITY TYPE | MHSDS |  | `Clinical_Response_Priority_Type_SCD` (to configure) | — |
| COMMUNITY CARE ACTIVITY TYPE | CSDS |  | `Community_Care_Activity_Type_SCD` (to configure) | — |
| COMMUNITY PERINATAL MENTAL HEALTH PARTNER ASSESSMENT OFFER INDICATOR | MHSDS |  | `Community_Perinatal_Mental_Health_Partner_Assessment_Offer_Indicator_SCD` (to configure) | — |
| COMMUNITY TREATMENT ORDER END REASON | MHSDS |  | `Community_Treatment_Order_End_Reason_SCD` (to configure) | — |
| COMPLEX SOCIAL FACTORS INDICATOR (AT ANTENATAL BOOKING) | MSDS |  | `Complex_Social_Factors_Indicator_SCD` (to configure) | — |
| CONSTANT SUPERVISION AND CARE REQUIRED DUE TO DISABILITY INDICATOR | MHSDS, CSDS |  | `Constant_Supervision_And_Care_Required_Due_To_Disability_Indicator_SCD` (to configure) | — |
| CONSULTATION MECHANISM (COMMUNITY CARE) | CSDS |  | `Consultation_Mechanism_SCD` (to configure) | — |
| CONSULTATION MECHANISM (MENTAL HEALTH) | MHSDS |  | `Consultation_Mechanism_SCD` (to configure) | `MH.HCPConsultationMedium` |
| CONSULTATION MEDIUM USED | MSDS |  | None: UKHFD's Consultation_Medium_Used_SCD is discontinued; its replacement is to confirm in Data_Dictionary_Table_Name_Changes (Q42) | — |
| CONSULTATION TYPE | MHSDS, MSDS, CSDS | yes | `Consultation_Type_SCD` (to configure) | — |
| CONTINUITY OF CARER PATHWAY INDICATOR | MSDS |  | `Continuity_Of_Carer_Pathway_Indicator_SCD` (to configure) | — |
| DEATH LOCATION TYPE CODE (ACTUAL) | CSDS |  | `Death_Location_Type_Code_SCD` (to configure) | — |
| DEATH LOCATION TYPE CODE (PREFERRED) | CSDS |  | `Death_Location_Type_Code_SCD` (to configure) | — |
| DEATH NOT AT PREFERRED LOCATION REASON | CSDS |  | `Death_Not_At_Preferred_Location_Reason_SCD` (to configure) | — |
| DELIVERED IN WATER INDICATOR | MSDS |  | `Delivered_In_Water_Indicator_SCD` (to configure) | — |
| DELIVERY METHOD CODE | MSDS | yes | `Delivery_Method_Code_SCD` (to configure) | — |
| DESTINATION OF DISCHARGE (HOSPITAL PROVIDER SPELL) | MHSDS | yes | `Destination_Of_Discharge_SCD` (to configure) | `IP.DischargeDestination` |
| DIAGNOSIS SCHEME IN USE | MSDS |  | `Diagnosis_Scheme_In_Use_SCD` (to configure) | — |
| DIAGNOSIS SCHEME IN USE (COMMUNITY CARE) | CSDS |  | `Diagnosis_Scheme_In_Use_SCD` (to configure) | — |
| DIAGNOSIS SCHEME IN USE (MENTAL HEALTH) | MHSDS |  | `Diagnosis_Scheme_In_Use_SCD` (to configure) | — |
| DISABILITY CODE | MHSDS, CSDS |  | `Disability_Code_SCD` (to configure) | — |
| DISABILITY IMPACT PERCEPTION | MHSDS, CSDS |  | `Disability_Impact_Perception_SCD` (to configure) | — |
| DISABILITY INDICATOR (AT ANTENATAL BOOKING) | MSDS |  | `Disability_Indicator_SCD` (to configure) | — |
| DISCHARGE DESTINATION CODE (HOSPITAL PROVIDER SPELL) | MSDS |  | None: UKHFD's Discharge_Destination_SCD is discontinued, replaced by a renamed table (to confirm in Data_Dictionary_Table_Name_Changes; likely Destination_Of_Discharge_SCD, Q42) | — |
| DISCHARGE DESTINATION CODE (MOTHER POST DELIVERY HOSPITAL PROVIDER SPELL) | MSDS |  | None: UKHFD's Discharge_Destination_SCD is discontinued, replaced by a renamed table (to confirm in Data_Dictionary_Table_Name_Changes; likely Destination_Of_Discharge_SCD, Q42) | — |
| DISCHARGE METHOD CODE (HOSPITAL PROVIDER SPELL) | MSDS |  | None: UKHFD's Discharge_Method_SCD is discontinued, replaced by a renamed table (to confirm in Data_Dictionary_Table_Name_Changes; likely Method_Of_Discharge_SCD, Q42) | — |
| DISCHARGE METHOD CODE (MOTHER POST DELIVERY HOSPITAL PROVIDER SPELL) | MSDS |  | None: UKHFD's Discharge_Method_SCD is discontinued, replaced by a renamed table (to confirm in Data_Dictionary_Table_Name_Changes; likely Method_Of_Discharge_SCD, Q42) | — |
| DISCHARGE PLAN CONTENT AGREED BY | MHSDS |  | `Discharge_Plan_Content_Agreed_By_SCD` (to configure) | — |
| EDUCATIONAL ASSESSMENT OUTCOME | MHSDS, CSDS |  | `Educational_Assessment_Outcome_SCD` (to configure) | — |
| EMED3 FIT NOTE FOLLOW UP ASSESSMENT REQUIRED INDICATOR | MHSDS | yes | `Emed3_Fit_Note_Follow_Up_Assessment_Required_Indicator_SCD` (to configure) | — |
| EMED3 FIT NOTE ISSUER | MHSDS | yes | `Emed3_Fit_Note_Issuer_SCD` (to configure) | — |
| EMPLOYMENT STATUS | MHSDS, CSDS |  | `Employment_Status_SCD` (to configure) | `MH.EmploymentStatus` |
| EMPLOYMENT STATUS (MOTHER AT ANTENATAL BOOKING) | MSDS |  | `Employment_Status_SCD` (to configure) | — |
| EMPLOYMENT STATUS (PARTNER AT ANTENATAL BOOKING) | MSDS |  | `Employment_Status_SCD` (to configure) | — |
| ESCORTED MENTAL HEALTH LEAVE OF ABSENCE INDICATOR | MHSDS |  | `Escorted_Mental_Health_Leave_Of_Absence_Indicator_SCD` (to configure) | — |
| ETHNIC CATEGORY | MHSDS, CSDS | yes | `Ethnic_Category_Code_2001_SCD` (to configure) | `dbo.Ethnicity`; `dbo.Ethnicity2`; `dbo.EthnicityCode` |
| ETHNIC CATEGORY (BABY) | MSDS |  | `Ethnic_Category_Code_2001_SCD` (to configure) | `dbo.Ethnicity`; `dbo.Ethnicity2`; `dbo.EthnicityCode` |
| ETHNIC CATEGORY (MOTHER) | MSDS |  | `Ethnic_Category_Code_2001_SCD` (to configure) | `dbo.Ethnicity`; `dbo.Ethnicity2`; `dbo.EthnicityCode` |
| EX-BRITISH ARMED FORCES INDICATOR | MHSDS |  | `Ex_British_Armed_Forces_Indicator_SCD` (to configure) | — |
| FAMILY INVOLVED IN CARE PLAN INDICATOR | MHSDS |  | `Family_Involved_In_Care_Plan_Indicator_SCD` (to configure) | — |
| FAMILY NOT INVOLVED IN CARE PLAN REASON | MHSDS |  | `Family_Not_Involved_In_Care_Plan_Reason_SCD` (to configure) | — |
| FINDING SCHEME IN USE | MSDS |  | `Finding_Scheme_In_Use_SCD` (to configure) | — |
| FINDING SCHEME IN USE (COMMUNITY CARE) | CSDS |  | `Finding_Scheme_In_Use_SCD` (to configure) | — |
| FINDING SCHEME IN USE (MENTAL HEALTH) | MHSDS |  | `Finding_Scheme_In_Use_SCD` (to configure) | — |
| FOLIC ACID SUPPLEMENT STATUS (AT ANTENATAL BOOKING) | MSDS |  | `Folic_Acid_Supplement_Status_SCD` (to configure) | — |
| GENDER IDENTITY CODE | MHSDS |  | `Gender_Identity_Code_SCD` (to configure) | `dbo.Gender` |
| GENDER IDENTITY SAME AT BIRTH INDICATOR | MHSDS |  | `Gender_Identity_Same_At_Birth_Indicator_SCD` (to configure) | — |
| GROUP SESSION TYPE (COMMUNITY CARE) | CSDS |  | `Group_Session_Type_For_Community_Care_SCD` (to configure) | — |
| GROUP SESSION TYPE (MENTAL HEALTH) | MHSDS |  | `Group_Session_Type_For_Mental_Health_SCD` (to configure) | — |
| GROUP THERAPY INDICATOR | MSDS, CSDS |  | `Group_Therapy_Indicator_SCD` (to configure) | — |
| INDEPENDENT MENTAL CAPACITY ADVOCATE ASSIGNED INDICATOR | MHSDS |  | `Independent_Mental_Capacity_Advocate_Assigned_Indicator_SCD` (to configure) | — |
| INDEPENDENT MENTAL CAPACITY ADVOCATE REQUIRED INDICATOR | MHSDS |  | `Independent_Mental_Capacity_Advocate_Required_Indicator_SCD` (to configure) | — |
| INDEPENDENT MENTAL HEALTH ADVOCATE ASSIGNED INDICATOR | MHSDS |  | `Independent_Mental_Health_Advocate_Assigned_Indicator_SCD` (to configure) | — |
| INDEPENDENT MENTAL HEALTH ADVOCATE REQUIRED INDICATOR | MHSDS |  | `Independent_Mental_Health_Advocate_Required_Indicator_SCD` (to configure) | — |
| INDIRECT ACTIVITY PERSON CONSULTED TYPE | MHSDS |  | `Indirect_Activity_Person_Consulted_Type_SCD` (to configure) | — |
| INFANT PHYSICAL EXAMINATION RESULT (EYES) | CSDS |  | `Investigation_Examination_Result_SCD` (to configure) | — |
| INFANT PHYSICAL EXAMINATION RESULT (HEART) | CSDS |  | `Investigation_Examination_Result_SCD` (to configure) | — |
| INFANT PHYSICAL EXAMINATION RESULT (HIPS) | CSDS |  | `Investigation_Examination_Result_SCD` (to configure) | — |
| INFANT PHYSICAL EXAMINATION RESULT (TESTES) | CSDS |  | `Investigation_Examination_Result_SCD` (to configure) | — |
| INTERPRETER PRESENT AT CARE CONTACT INDICATION CODE | MHSDS |  | `Interpreter_Present_At_Care_Contact_Indication_Code_SCD` (to configure) | — |
| LABOUR OR DELIVERY ONSET METHOD CODE | MSDS | yes | `Labour_Or_Delivery_Onset_Method_SCD` (to configure) | — |
| LATE ANTENATAL BOOKING APPOINTMENT REASON | MSDS |  | `Late_Antenatal_Booking_Appointment_Reason_SCD` (to configure) | — |
| LOCKED WARD INDICATOR | MHSDS |  | `Locked_Ward_Indicator_SCD` (to configure) | — |
| LOOKED AFTER CHILD INDICATOR | MHSDS, CSDS |  | `Looked_After_Child_Indicator_SCD` (to configure) | — |
| LOOKED AFTER CHILD LEGAL STATUS | MHSDS |  | `Looked_After_Child_Legal_Status_SCD` (to configure) | — |
| MAIN SPECIALTY CODE (MENTAL HEALTH) | MHSDS |  | `Main_Specialty_Code_SCD` | `MH.StaffMainSpecialty` |
| MATERNAL CRITICAL INCIDENT INDICATOR | MSDS |  | `Maternal_Critical_Incident_Indicator_SCD` (to configure) | — |
| MATERNITY CARE PLAN TYPE | MSDS |  | `Maternity_Care_Plan_Type_SCD` (to configure) | — |
| MATERNITY CARE SETTING (ACTUAL PLACE OF BIRTH) | MSDS |  | `Maternity_Care_Setting_SCD` (to configure) | — |
| MATERNITY CARE SETTING (AT START OF INTRAPARTUM CARE) | MSDS |  | `Maternity_Care_Setting_SCD` (to configure) | — |
| MATERNITY CARE SETTING (OF PLANNED DELIVERY) | MSDS |  | `Maternity_Care_Setting_SCD` (to configure) | — |
| MATERNITY COMPLICATING DIAGNOSIS INDICATOR | MSDS |  | `Maternity_Complicating_Diagnosis_Indicator_SCD` (to configure) | — |
| MATERNITY PERSONALISED CARE PLAN INDICATOR | MSDS |  | `Maternity_Personalised_Care_Plan_Indicator_SCD` (to configure) | — |
| MENTAL HEALTH ABSENCE WITHOUT LEAVE END REASON | MHSDS |  | `Mental_Health_Absence_Without_Leave_End_Reason_SCD` (to configure) | — |
| MENTAL HEALTH ABSOLUTE DISCHARGE RESPONSIBILITY | MHSDS |  | `Mental_Health_Absolute_Discharge_Responsibility_SCD` (to configure) | — |
| MENTAL HEALTH ACT 2007 MENTAL CATEGORY | MHSDS |  | `Mental_Health_Act_2007_Mental_Category_SCD` (to configure) | `MH.MentalCategory` |
| MENTAL HEALTH ACT LEGAL STATUS CLASSIFICATION ASSIGNMENT PERIOD END REASON | MHSDS |  | `Mental_Health_Act_Legal_Status_Classification_Assignment_Period_End_Reason_SCD` (to configure) | — |
| MENTAL HEALTH ACT LEGAL STATUS CLASSIFICATION ASSIGNMENT PERIOD START REASON | MHSDS |  | `Mental_Health_Act_Legal_Status_Classification_Assignment_Period_Start_Reason_SCD` (to configure) | — |
| MENTAL HEALTH ACT LEGAL STATUS CLASSIFICATION CODE | MHSDS |  | `Mental_Health_Act_Legal_Status_Classification_Code_SCD` | `MH.LegalStatus` → `data_dictionary__mental_health_act_legal_status_classification_code` |
| MENTAL HEALTH ADMITTED PATIENT CLASSIFICATION TYPE | MHSDS |  | `Mental_Health_Admitted_Patient_Classification_Type_SCD` (to configure) | — |
| MENTAL HEALTH CLINICALLY READY FOR DISCHARGE PERIOD ATTRIBUTABLE TO INDICATION CODE | MHSDS |  | `Mental_Health_Clinically_Ready_For_Discharge_Period_Attributable_To_Indication_Code_SCD` (to configure) | — |
| MENTAL HEALTH CLINICALLY READY FOR DISCHARGE PERIOD DELAY REASON | MHSDS |  | `Mental_Health_Clinically_Ready_For_Discharge_Period_Delay_Reason_SCD` (to configure) | `MH.DelayedDischargeReason` |
| MENTAL HEALTH CONDITIONAL DISCHARGE END REASON | MHSDS |  | `Mental_Health_Conditional_Discharge_End_Reason_SCD` (to configure) | — |
| MENTAL HEALTH DROP IN CONTACT OUTCOME | MHSDS |  | `Mental_Health_Drop_In_Contact_Outcome_SCD` (to configure) | — |
| MENTAL HEALTH DROP IN CONTACT SERVICE TYPE | MHSDS |  | `Service_Or_Team_Type_For_Mental_Health_SCD` (to configure) | — |
| MENTAL HEALTH LEAVE OF ABSENCE END REASON | MHSDS |  | `Mental_Health_Leave_Of_Absence_End_Reason_SCD` (to configure) | — |
| MENTAL HEALTH PREDICTION AND DETECTION INDICATOR (AT ANTENATAL BOOKING) | MSDS |  | `Mental_Health_Prediction_And_Detection_Indicator_SCD` (to configure) | — |
| MENTAL HEALTH SERVICE OR TEAM INTENDED PATIENT AGE GROUP | MHSDS |  | `Mental_Health_Service_Or_Team_Intended_Patient_Age_Group_SCD` (to configure) | — |
| METHOD OF ADMISSION (MENTAL HEALTH HOSPITAL PROVIDER SPELL) | MHSDS |  | `Method_Of_Admission_SCD` (to configure) | — |
| METHOD OF DISCHARGE (MENTAL HEALTH HOSPITAL PROVIDER SPELL) | MHSDS |  | `Method_Of_Discharge_SCD` (to configure) | — |
| METHOD OF ESTIMATED DATE OF DELIVERY (AGREED) | MSDS |  | `Method_Of_Estimated_Date_Of_Delivery_SCD` (to configure) | — |
| NEONATAL CRITICAL CARE ADMISSION INDICATOR | MSDS |  | `Neonatal_Critical_Care_Admission_Indicator_SCD` (to configure) | — |
| NEONATAL CRITICAL INCIDENT INDICATOR | MSDS |  | `Neonatal_Critical_Incident_Indicator_SCD` (to configure) | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (CONGENITAL HYPOTHYROIDISM) | CSDS |  | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` (to configure) | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (CYSTIC FIBROSIS) | CSDS |  | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` (to configure) | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (GLUTARIC ACIDURIA TYPE 1) | CSDS |  | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` (to configure) | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (HOMOCYSTINURIA) | CSDS |  | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` (to configure) | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (ISOVALERIC ACIDURIA) | CSDS |  | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` (to configure) | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (MAPLE SYRUP URINE DISEASE) | CSDS |  | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` (to configure) | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (MEDIUM CHAIN ACYL-COA DEHYDROGENASE DEFICIENCY) | CSDS |  | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` (to configure) | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (PHENYLKETONURIA) | CSDS |  | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` (to configure) | — |
| NEWBORN BLOOD SPOT TEST OUTCOME STATUS CODE (SICKLE CELL DISEASE) | CSDS |  | `Newborn_Blood_Spot_Test_Outcome_Status_SCD` (to configure) | — |
| NEWBORN HEARING AUDIOLOGY OUTCOME | CSDS |  | `Newborn_Hearing_Audiology_Outcome_SCD` (to configure) | — |
| NEWBORN HEARING SCREENING OUTCOME | CSDS |  | `Newborn_Hearing_Screening_Outcome_SCD` (to configure) | — |
| NHS NUMBER STATUS INDICATOR CODE | CSDS | yes | `NHS_Number_Status_Indicator_Code_SCD` (to configure) | — |
| NHS NUMBER STATUS INDICATOR CODE (BABY) | MSDS | yes | `NHS_Number_Status_Indicator_Code_SCD` (to configure) | — |
| NHS NUMBER STATUS INDICATOR CODE (MENTAL HEALTH AND MATERNITY) | MHSDS |  | `NHS_Number_Status_Indicator_Code_SCD` (to configure) | — |
| NHS NUMBER STATUS INDICATOR CODE (MOTHER) | MSDS, CSDS | yes | `NHS_Number_Status_Indicator_Code_SCD` (to configure) | — |
| OBSERVATION SCHEME IN USE | MSDS |  | `Observation_Scheme_In_Use_SCD` (to configure) | — |
| OBSERVATION SCHEME IN USE (COMMUNITY CARE) | CSDS |  | `Observation_Scheme_In_Use_SCD` (to configure) | — |
| OFFENCE HISTORY INDICATION CODE | MHSDS |  | `Offence_History_Indication_Code_SCD` (to configure) | — |
| OFFER STATUS (DATING ULTRASOUND SCAN) | MSDS |  | `Offer_Status_Dating_Ultrasound_Scan_SCD` (to configure) | — |
| ONWARD REFERRAL REASON (COMMUNITY CARE) | CSDS |  | `Onward_Referral_Reason_SCD` (to configure) | — |
| ONWARD REFERRAL REASON (MENTAL HEALTH SERVICES DATA SET) | MHSDS |  | `Onward_Referral_Reason_SCD` (to configure) | — |
| OTHER PERSON IN ATTENDANCE AT CARE CONTACT | MHSDS |  | `Other_Person_In_Attendance_At_Care_Contact_SCD` (to configure) | — |
| OTHER REASON FOR REFERRAL (COMMUNITY CARE) | CSDS |  | `Reason_For_Referral_To_Community_Care_SCD` (to configure) | — |
| OTHER REASON FOR REFERRAL (MENTAL HEALTH) | MHSDS |  | `Reason_For_Referral_To_Mental_Health_SCD` (to configure) | — |
| OVERSEAS VISITOR CHARGING CATEGORY | MHSDS, MSDS, CSDS | yes | `Overseas_Visitor_Charging_Category_SCD` (to configure) | — |
| PARENTAL RESPONSIBILITIES INDICATOR | MHSDS |  | `Parental_Responsibilities_Indicator_SCD` (to configure) | — |
| PATIENT CLASSIFICATION CODE | MSDS | yes | `Patient_Classification_SCD` (to configure) | `dbo.PatientClassification` |
| PATIENT DIAGNOSIS STATUS (AUTISM) | MHSDS |  | `Patient_Diagnosis_Status_For_Autism_SCD` (to configure) | — |
| PATIENT DIAGNOSIS STATUS (LEARNING DISABILITY) | MHSDS |  | `Patient_Diagnosis_Status_For_Learning_Disability_SCD` (to configure) | — |
| PATIENT PRIMARY EMPLOYMENT CONTRACT TYPE (MENTAL HEALTH) | MHSDS |  | `Patient_Primary_Employment_Contract_Type_For_Mental_Health_SCD` (to configure) | — |
| PATIENT SELF-DIRECTED DIGITAL INTERVENTION MECHANISM (PRIMARY) | MHSDS |  | `Patient_Self_Directed_Digital_Intervention_Mechanism_SCD` (to configure) | — |
| PERSON AT RISK OF UNEXPECTED DEATH INDICATOR | CSDS |  | `Person_At_Risk_Of_Unexpected_Death_Indicator_SCD` (to configure) | — |
| PERSON MARITAL STATUS | MHSDS | yes | `Person_Marital_Status_SCD` (to configure) | `MH.MaritalStatus` |
| PERSON PHENOTYPIC SEX | MSDS | yes | `Person_Phenotypic_Sex_Classification_SCD` (to configure) | `dbo.Gender` |
| PERSON RELATIONSHIP (MAIN CARER) | CSDS |  | `Relationship_To_Person_For_Community_SCD` (to configure) | — |
| PERSON STATED GENDER CODE | MHSDS, CSDS | yes | `Person_Stated_Gender_Code_SCD` (to configure) | `dbo.Gender` |
| PLACE OF SAFETY INDICATOR | MHSDS |  | `Place_Of_Safety_Indicator_SCD` (to configure) | — |
| PLANNED CARE CONTACT INDICATOR | MHSDS |  | `Planned_Care_Contact_Indicator_SCD` (to configure) | — |
| PLANNED DELIVERY SETTING CHANGE REASON (ANTENATAL) | MSDS |  | `Planned_Delivery_Setting_Change_Reason_SCD` (to configure) | — |
| PLANNED DELIVERY SETTING CHANGE REASON (LABOUR) | MSDS |  | `Planned_Delivery_Setting_Change_Reason_SCD` (to configure) | — |
| PLANNED DESTINATION OF DISCHARGE (HOSPITAL PROVIDER SPELL) | MHSDS |  | `Planned_Destination_Of_Discharge_SCD` (to configure) | — |
| POLICE RESTRAINT OR FORCE USED INDICATOR | MHSDS |  | `Police_Restraint_Or_Force_Used_Indicator_SCD` (to configure) | — |
| PREFERRED DEATH LOCATION DISCUSSED INDICATOR | CSDS |  | `Preferred_Death_Location_Discussed_Indicator_SCD` (to configure) | — |
| PREGNANCY OUTCOME | MSDS |  | `Pregnancy_Outcome_SCD` (to configure) | — |
| PRESENTATION OF FETUS AT ONSET OF LABOUR OR DELIVERY | MSDS |  | `Presentation_Of_Fetus_SCD` (to configure) | — |
| PRESENTING COMPLAINT CODING SIGNIFICANCE | MHSDS |  | `Presenting_Complaint_Coding_Significance_SCD` (to configure) | — |
| PRIMARY DISCHARGE REASON (MOTHER MATERNITY SERVICES) | MSDS |  | `Discharge_Reason_For_Mother_Maternity_Services_SCD` (to configure) | — |
| PRIMARY REASON FOR REFERRAL (COMMUNITY CARE) | CSDS |  | `Reason_For_Referral_To_Community_Care_SCD` (to configure) | — |
| PRIMARY REASON FOR REFERRAL (MENTAL HEALTH) | MHSDS |  | `Reason_For_Referral_To_Mental_Health_SCD` (to configure) | — |
| PRIORITY TYPE CODE | CSDS | yes | `Priority_Type_SCD` (to configure) | `OP.PriorityType` |
| PROCEDURE SCHEME IN USE | MSDS |  | `Procedure_Scheme_In_Use_SCD` (to configure) | — |
| PROCEDURE SCHEME IN USE (COMMUNITY CARE) | CSDS |  | `Procedure_Scheme_In_Use_SCD` (to configure) | — |
| PROFESSIONAL REGISTRATION BODY CODE | MHSDS, MSDS, CSDS |  | `Professional_Registration_Body_Code_SCD` (to configure) | `dbo.ProfessionalRegistrationBody` |
| REASON FOR OUT OF AREA REFERRAL (ADULT ACUTE MENTAL HEALTH) | MHSDS |  | `Reason_For_Out_Of_Area_Referral_For_Adult_Acute_Mental_Health_SCD` (to configure) | — |
| REASON PATIENT DOES NOT HAVE INDEPENDENT MENTAL CAPACITY ADVOCATE | MHSDS |  | `Reason_Patient_Does_Not_Have_Independent_Mental_Capacity_Advocate_SCD` (to configure) | — |
| REASON PATIENT DOES NOT HAVE INDEPENDENT MENTAL HEALTH ADVOCATE | MHSDS |  | `Reason_Patient_Does_Not_Have_Independent_Mental_Health_Advocate_SCD` (to configure) | — |
| REASONABLE ADJUSTMENT MADE INDICATOR | MHSDS |  | `Reasonable_Adjustment_Made_Indicator_SCD` (to configure) | — |
| REASONABLE ADJUSTMENT REQUIRED INDICATOR | MHSDS |  | `Reasonable_Adjustment_Required_Indicator_SCD` (to configure) | — |
| REFERRAL CLOSURE REASON | MHSDS, CSDS |  | `Referral_Closure_Reason_SCD` (to configure) | `MH.ReferralEndReason` |
| REFERRAL REJECTION REASON | MHSDS, CSDS |  | `Referral_Rejection_Reason_SCD` (to configure) | — |
| REFERRAL TO TREATMENT PERIOD STATUS | MHSDS, CSDS | yes | `Referral_To_Treatment_Period_Status_SCD` | `dbo.RTTPeriodStatus` → `data_dictionary__referral_to_treatment_period_status` |
| REFERRED OUT OF AREA REASON (ADULT ACUTE MENTAL HEALTH) | MHSDS |  | `Referred_Out_Of_Area_Reason_For_Adult_Acute_Mental_Health_SCD` (to configure) | — |
| REFERRING CARE PROFESSIONAL STAFF GROUP (COMMUNITY CARE) | CSDS |  | `Referring_Care_Professional_Staff_Group_For_Community_Care_SCD` (to configure) | — |
| REFERRING CARE PROFESSIONAL TYPE (MENTAL HEALTH) | MHSDS |  | `Referring_Care_Professional_Type_Mental_Health_SCD` (to configure) | — |
| RESTRICTIVE INTERVENTION POST-INCIDENT REVIEW HELD INDICATOR (CARE PERSONNEL) | MHSDS |  | `Restrictive_Intervention_Post_Incident_Review_Held_Indicator_SCD` (to configure) | — |
| RESTRICTIVE INTERVENTION POST-INCIDENT REVIEW HELD INDICATOR (PATIENT) | MHSDS |  | `Restrictive_Intervention_Post_Incident_Review_Held_Indicator_SCD` (to configure) | — |
| RESTRICTIVE INTERVENTION POST-INCIDENT REVIEW NOT HELD REASON (PATIENT) | MHSDS |  | `Restrictive_Intervention_Post_Incident_Review_Not_Held_Reason_For_Patient_SCD` (to configure) | — |
| RESTRICTIVE INTERVENTION REASON | MHSDS |  | `Restrictive_Intervention_Reason_SCD` (to configure) | — |
| RESTRICTIVE INTERVENTION RESTRAINT INJURY INDICATOR (CARE PERSONNEL) | MHSDS |  | `Restrictive_Intervention_Restraint_Injury_Indicator_SCD` (to configure) | — |
| RESTRICTIVE INTERVENTION RESTRAINT INJURY INDICATOR (OTHER PERSON) | MHSDS |  | `Restrictive_Intervention_Restraint_Injury_Indicator_SCD` (to configure) | — |
| RESTRICTIVE INTERVENTION RESTRAINT INJURY INDICATOR (PATIENT) | MHSDS |  | `Restrictive_Intervention_Restraint_Injury_Indicator_SCD` (to configure) | — |
| RESTRICTIVE INTERVENTION TYPE | MHSDS |  | `Restrictive_Intervention_Type_SCD` (to configure) | — |
| SAFEGUARDING VULNERABILITY FACTORS INDICATOR | CSDS |  | `Safeguarding_Vulnerability_Factors_Indicator_SCD` (to configure) | — |
| SAFEGUARDING VULNERABILITY FACTORS TYPE | CSDS |  | `Safeguarding_Vulnerability_Factors_Type_SCD` (to configure) | — |
| SECURE CHILDRENS HOME PLACEMENT TYPE | MHSDS |  | `Secure_Childrens_Home_Placement_Type_SCD` (to configure) | — |
| SERVICE OR TEAM TYPE (MENTAL HEALTH) | MHSDS |  | `Service_Or_Team_Type_For_Mental_Health_SCD` (to configure) | `MH.MHClinicalTeam` |
| SERVICE OR TEAM TYPE REFERRED TO (COMMUNITY CARE) | CSDS |  | `Service_Or_Team_Type_Referred_To_For_Community_Care_SCD` (to configure) | — |
| SERVICE OR TEAM TYPE REFERRED TO (MENTAL HEALTH) | MHSDS |  | `Service_Or_Team_Type_For_Mental_Health_SCD` (to configure) | — |
| SETTLED ACCOMMODATION INDICATOR | MHSDS |  | `Settled_Accommodation_Indicator_SCD` (to configure) | `MH.SettledAccommodation` |
| SITUATION SCHEME IN USE | MSDS |  | `Situation_Scheme_In_Use_SCD` (to configure) | — |
| SKIN TO SKIN CONTACT INDICATOR (WITHIN ONE HOUR) | MSDS |  | `Skin_To_Skin_Contact_Indicator_SCD` (to configure) | — |
| SOURCE OF ADMISSION CODE (HOSPITAL PROVIDER SPELL) | MSDS |  | `Source_Of_Admission_SCD` (to configure) | — |
| SOURCE OF REFERRAL FOR COMMUNITY | CSDS |  | `Source_Of_Referral_For_Community_SCD` (to configure) | — |
| SOURCE OF REFERRAL FOR MATERNITY | MSDS |  | `Source_Of_Referral_For_Maternity_SCD` (to configure) | — |
| SOURCE OF REFERRAL FOR MENTAL HEALTH SERVICES DATA SET | MHSDS |  | `Source_Of_Referral_For_Mental_Health_Services_Data_Set_SCD` (to configure) | `MH.ReferralSource` |
| SPECIAL EDUCATIONAL NEED TYPE | CSDS |  | `Special_Educational_Need_Type_SCD` (to configure) | — |
| SUPPORT STATUS INDICATOR (AT ANTENATAL BOOKING) | MSDS |  | `Support_Status_Indicator_SCD` (to configure) | — |
| TREATMENT FUNCTION CODE (MATERNITY) | MSDS |  | `Treatment_Function_Code_SCD` | — |
| TREATMENT FUNCTION CODE (MENTAL HEALTH) | MHSDS |  | `Treatment_Function_Code_SCD` | — |
| WAITING TIME MEASUREMENT TYPE (COMMUNITY CARE) | CSDS |  | `Waiting_Time_Measurement_Type_For_Community_Care_SCD` (to configure) | — |
| WAITING TIME MEASUREMENT TYPE (MENTAL HEALTH) | MHSDS |  | `Waiting_Time_Measurement_Type_SCD` (to configure) | — |
| WARD INTENDED AGE GROUP (MENTAL HEALTH) | MHSDS |  | `Ward_Intended_Age_Group_For_Mental_Health_SCD` (to configure) | `MH.WardStayIntAgeGroup` |
| WARD INTENDED CLINICAL CARE INTENSITY (MENTAL HEALTH) | MHSDS |  | `Ward_Intended_Clinical_Care_Intensity_SCD` (to configure) | `MH.WardStayIntClinicalCare` |
| WARD INTENDED SEX OF PATIENTS | MHSDS | yes | `Ward_Intended_Sex_Of_Patients_SCD` (to configure) | — |
| WARD SECURITY LEVEL | MHSDS | yes | `Ward_Security_Level_SCD` (to configure) | `MH.WardStaySecurity` |
| WARD SETTING TYPE (MENTAL HEALTH) | MHSDS |  | `Ward_Setting_Type_For_Mental_Health_SCD` (to configure) | — |
| WEEKLY HOURS WORKED | MHSDS, CSDS |  | `Weekly_Hours_Worked_SCD` (to configure) | `MH.HoursWorked` |
| YOUNG CARER INDICATOR | MHSDS |  | `Young_Carer_Indicator_SCD` (to configure) | — |
