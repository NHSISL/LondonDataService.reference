{#-
    Each OPCS-4 code with its description, chapter, category and the scrutiny fields of OPCS-4's
    metadata file: ETL01's Publish.dbo_Procedure, keyed by the code instead of surrogate keys
    (docs/icd10-opcs4.md). UKHFD's tables hold each code in each OPCS-4 version; the latest of
    each code is used (docs/icd10-opcs4.md#one-row-per-code).
-#}
with titles as (
    select
        "Code_Without_Decimal" as code,
        "Code_With_Decimal" as code_with_decimal,
        "Title" as description,
        "OPCS_Version" as opcs_version,
        "Effective_From" as effective_from,
        "Effective_To" as effective_to
    from {{ source('ukhd__opcs4', 'dim_Codes_And_Titles') }}
    qualify row_number() over (
        partition by "Code_Without_Decimal"
        order by "Effective_From" desc nulls last, "OPCS_Version" desc nulls last, "Code_With_Decimal"
    ) = 1
),

metadata as (
    select
        "Operation_Code_With_Decimal" as code_with_decimal,
        "Status_Of_Operation" as status_of_operation,
        "Sex_Absolute" as sex_absolute,
        "Sex_Scrutiny" as sex_scrutiny,
        "Method_Of_Delivery_Code" as method_of_delivery_code,
        "Selection_Indicators" as selection_indicators
    from {{ source('ukhd__opcs4', 'dim_Meta_Data') }}
    qualify row_number() over (
        partition by "Operation_Code_With_Decimal"
        -- Versions are text (`4.9`, `4.10`): the longer is the later.
        order by
            "Effective_From" desc nulls last,
            length("OPCS_Version") desc nulls last,
            "OPCS_Version" desc
    ) = 1
),

-- Each 3-character code's chapter and subchapter, from its latest version. Overflow codes (`O01`
-- to `O56`) belong to other chapters (`O01` to `L`): docs/icd10-opcs4.md#chapters.
code_chapters as (
    select
        "OPCS4_Code" as category_code,
        "OPCS4_Chapter_Code" as chapter_code,
        "OPCS4_SubChapter_Description" as subchapter
    from {{ source('ukhd__opcs4', 'dim_Codes_With_Chapters_And_SubChapters_SCD') }}
    qualify row_number() over (
        partition by "OPCS4_Code"
        -- Versions are text (`4.9`, `4.10`): the longer is the later.
        order by
            "Is_Latest" desc nulls last,
            "Effective_Snapshot_Date" desc nulls last,
            length("OPCS4_Version") desc nulls last,
            "OPCS4_Version" desc
    ) = 1
),

chapters as (
    select
        "OPCS4_Chapter" as chapter_code,
        "OPCS4_Chapter_Description" as chapter
    from {{ source('ukhd__opcs4', 'dim_OPCS4_Chapter') }}
    qualify row_number() over (
        partition by "OPCS4_Chapter"
        order by "Effective_From" desc nulls last
    ) = 1
)

select
    titles.code,
    titles.code_with_decimal,
    titles.description,
    -- The chapter of its 3-character code, else the code's first character.
    coalesce(code_chapters.chapter_code, left(titles.code, 1)) as chapter_code,
    chapters.chapter,
    code_chapters.subchapter,
    -- The category is the 3-character code's title (ETL01 filled a missing category from it).
    category.description as category,
    metadata.status_of_operation,
    metadata.sex_absolute,
    metadata.sex_scrutiny,
    metadata.method_of_delivery_code,
    metadata.selection_indicators,
    titles.opcs_version,
    titles.effective_from,
    titles.effective_to
from titles
left join code_chapters
    on left(titles.code, 3) = code_chapters.category_code
left join chapters
    on coalesce(code_chapters.chapter_code, left(titles.code, 1)) = chapters.chapter_code
left join titles as category
    on left(titles.code, 3) = category.code
left join metadata
    on titles.code_with_decimal = metadata.code_with_decimal
