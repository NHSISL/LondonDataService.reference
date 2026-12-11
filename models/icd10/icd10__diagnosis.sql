{#-
    Each ICD-10 code with its description, modifiers, chapter and subchapter, and the sex and ages
    it applies to: ETL01's Publish.dbo_Diagnosis, keyed by the code instead of surrogate keys
    (docs/icd10-opcs4.md). UKHFD's table holds each code in each ICD-10 version; the latest
    version of each code is used (docs/icd10-opcs4.md#one-row-per-code).
-#}
with codes as (
    select *
    from {{ source('ukhd__icd10', 'dim_Codes_And_Titles_And_MetaData') }}
    qualify row_number() over (
        partition by "Code"
        order by "Effective_From" desc nulls last, "ICD_Version" desc nulls last, "Alt_Code"
    ) = 1
),

described as (
    select
        *,
        case
            when "Modifier_4" is not null and "Modifier_5" is null then "Modifier_4"
            when "Modifier_4" is null and "Modifier_5" is not null then "Modifier_5"
            when "Modifier_4" is not null and "Modifier_5" is not null
                then "Modifier_4" || ' AND ' || "Modifier_5"
        end as modifiers
    from codes
)

select
    described."Alt_Code" as code,
    described."Code" as code_with_decimal,
    -- The description with its modifiers in brackets, as ETL01.
    described."Description" || coalesce(' (' || described.modifiers || ')', '') as description,
    described."Description" as short_description,
    described.modifiers,
    described."Chapter_Number" as chapter_number,
    -- ICD-10's chapters are given only from 1 April 2012 (as ETL01).
    case
        when described."Effective_From" >= cast('2012-04-01' as date) then described."Chapter_Description"
        else 'No Chapter (ICD-10 2000)'
    end as chapter,
    described."Category_1_Description" as subchapter,
    -- The category is the 3-character code's description (its own, for a 3-character code).
    category."Description" as category,
    described."Gender_Mask" as gender_mask,
    described."Min_Age" as min_age,
    described."Max_Age" as max_age,
    described."ICD_Version" as icd_version,
    described."Effective_From" as effective_from,
    described."Effective_To" as effective_to
from described
left join codes as category
    on left(described."Code", 3) = category."Code"
