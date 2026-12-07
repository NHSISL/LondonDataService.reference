{#-
    The rows of the latest ECDS Technical Output Specification file in UKHD's ECDS_TOS.Code_Sets
    (the file most recently loaded), typed as ETL01's Publish.ECDS_ETOS_* procedures typed them.
    Each ecds_etos__<sheet> model is one sheet of it: docs/ecds-etos.md.
-#}
with code_sets as (
    select * from {{ source('ukhd__ecds_tos', 'dim_Code_Sets') }}
),

files as (
    select
        "File_Name" as file_name,
        max("Created_Date") as loaded_at
    from code_sets
    group by "File_Name"
),

latest_file as (
    select file_name
    from files
    qualify row_number() over (order by loaded_at desc, file_name desc) = 1
)

select
    code_sets."Sheet_Name" as sheet_name,
    code_sets."ECDS_UniqueID" as ecds_unique_id,
    code_sets."REFSET_UniqueID" as refset_unique_id,
    code_sets."SNOMED_Code" as snomed_code,
    code_sets."SNOMED_UK_Preferred_Term" as snomed_uk_preferred_term,
    code_sets."SNOMED_Fully_Specified_Name" as snomed_fully_specified_name,
    code_sets."ECDS_Description" as ecds_description,
    code_sets."ECDS_Group1" as ecds_group1,
    code_sets."ECDS_Group2" as ecds_group2,
    code_sets."ECDS_Group3" as ecds_group3,
    try_cast(code_sets."Flag_Allergy" as boolean) as is_allergy,
    try_cast(code_sets."Flag_NotifiableDisease" as boolean) as is_notifiable_disease,
    try_cast(code_sets."Flag_Injury" as boolean) as is_injury,
    try_cast(code_sets."Flag_Male" as boolean) as is_male,
    try_cast(code_sets."Flag_Female" as boolean) as is_female,
    try_cast(code_sets."Flag_SDEC" as boolean) as is_sdec,
    try_cast(code_sets."Flag_ADS" as boolean) as is_ads,
    try_cast(code_sets."Flag_Pain" as boolean) as is_pain,
    code_sets."ICD10_Mapping" as icd10_mapping,
    code_sets."ICD10_Description" as icd10_description,
    code_sets."ICD11_Mapping" as icd11_mapping,
    code_sets."ICD11_Description" as icd11_description,
    code_sets."PbR_Category" as pbr_category,
    code_sets."CDS_Code_Mapping_Used_For_HRG_Grouping" as cds_code_mapping_used_for_hrg_grouping,
    code_sets."CDS_Investigation_Mapping_That_Is_Used_For_HRG_Grouping" as cds_investigation_mapping_used_for_hrg_grouping,
    code_sets."CDS_Treatment_Mapping_That_Is_Used_For_HRG_Grouping" as cds_treatment_mapping_used_for_hrg_grouping,
    try_cast(code_sets."Sort1" as smallint) as sort1,
    try_cast(code_sets."Sort2" as smallint) as sort2,
    try_cast(code_sets."Sort3" as smallint) as sort3,
    try_cast(code_sets."Sort4" as smallint) as sort4,
    code_sets."Notes" as notes,
    code_sets."Valid_From" as valid_from,
    code_sets."Valid_To" as valid_to,
    -- As ETL01's dv_IsActive, on the day of the build.
    case
        when code_sets."REFSET_UniqueID" = 'Code deprecated' then false
        when code_sets."Valid_To" is null then true
        when code_sets."Valid_To" > current_date then true
        else false
    end as is_active,
    code_sets."File_Name" as file_name
from code_sets
inner join latest_file
    on code_sets."File_Name" = latest_file.file_name
