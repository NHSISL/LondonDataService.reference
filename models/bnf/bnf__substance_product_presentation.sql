{#-
    The BNF's chemical substances, products and presentations, from NHSBSA's BNF codes
    (bnf__bnf_code_information): ETL01's dbo.BNF_Substance_Product_Presentation, keyed by the code
    (docs/bnf.md).
-#}
with named as (
    {{ lds_reference.bnf_level(1, 'bnf_chemical_substance_code', 'bnf_chemical_substance', '00') }}
    union all
    {{ lds_reference.bnf_level(2, 'bnf_product_code', 'bnf_product', '00') }}
    union all
    {{ lds_reference.bnf_level(3, 'bnf_presentation_code', 'bnf_presentation') }}
),

levels as (
    select
        level_number,
        code,
        name,
        max(case when is_in_source then 1 else 0 end) over (partition by code) = 1 as is_in_source
    from named
    qualify row_number() over (
        partition by code
        order by row_count desc, latest_effective_from desc, name
    ) = 1
),

substances as (
    select code, name as path, 1 as path_depth
    from levels
    where level_number = 1
),

-- A product's path starts at its substance; one without a substance starts its own (as ETL01).
products as (
    select
        product.code,
        coalesce(substances.path || ' > ' || product.name, product.name) as path,
        coalesce(substances.path_depth + 1, 1) as path_depth,
        substances.code as parent_code
    from levels as product
    left join substances
        on substances.code = left(product.code, 9)
    where product.level_number = 2
),

-- Likewise a presentation's starts at its product; one without a product starts its own.
presentations as (
    select
        presentation.code,
        coalesce(products.path || ' > ' || presentation.name, presentation.name) as path,
        coalesce(products.path_depth + 1, 1) as path_depth,
        products.code as parent_code
    from levels as presentation
    left join products
        on products.code = left(presentation.code, 11)
    where presentation.level_number = 3
),

paths as (
    select code, path, path_depth, cast(null as {{ dbt.type_string() }}) as parent_code from substances
    union all
    select code, path, path_depth, parent_code from products
    union all
    select code, path, path_depth, parent_code from presentations
),

chapters as (
    select chapter_code from {{ ref('bnf__chapter') }}
),

-- A generic presentation has 'AA' in place of the product (characters 10 and 11).
generics as (
    select code
    from levels
    where level_number = 3 and length(code) = 15 and substr(code, 10, 2) = 'AA'
),

-- A branded presentation's generic equivalent: the same substance, 'AA', and its own last two
-- characters as the strength and formulation (as ETL01, the first such code).
generic_equivalents as (
    select presentation.code, min(generics.code) as generic_equivalent_code
    from levels as presentation
    inner join generics
        on substr(generics.code, 1, 9) = left(presentation.code, 9)
        and substr(generics.code, 12, 2) = right(presentation.code, 2)
    where presentation.level_number = 3
        and length(presentation.code) = 15
        and substr(presentation.code, 10, 2) <> 'AA'
    group by presentation.code
)

select
    levels.code,
    case levels.level_number
        when 1 then 'Chemical substance'
        when 2 then 'Product'
        when 3 then 'Presentation'
    end as level,
    levels.level_number,
    levels.name,
    paths.path,
    paths.path_depth,
    paths.parent_code,
    coalesce(chapter_7.chapter_code, chapter_6.chapter_code, chapter_4.chapter_code, chapter_2.chapter_code) as chapter_code,
    generics.code is not null as is_generic,
    generic_equivalents.generic_equivalent_code,
    levels.is_in_source
from levels
inner join paths
    on levels.code = paths.code
left join chapters as chapter_7
    on chapter_7.chapter_code = left(levels.code, 7)
left join chapters as chapter_6
    on chapter_6.chapter_code = left(levels.code, 6)
left join chapters as chapter_4
    on chapter_4.chapter_code = left(levels.code, 4)
left join chapters as chapter_2
    on chapter_2.chapter_code = left(levels.code, 2)
left join generics
    on levels.code = generics.code
left join generic_equivalents
    on levels.code = generic_equivalents.code
