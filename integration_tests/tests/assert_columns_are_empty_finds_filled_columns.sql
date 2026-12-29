-- The columns_are_empty test (which the generator puts on the share tables a schema layout drops
-- empty columns from) finds each column holding a value, counts rows of non-blank text only, and
-- finds nothing in an empty column. Fails with any difference from the expected counts.
with found as (
    {{ lds_reference.filled_columns(
        source('ukhd__data_dictionary', 'dim_Example_Ward_Type_SCD'),
        ['Sub_Code1_Text', 'Category', 'Notes']
    ) }}
),

expected as (
    select 'Category' as column_name, 2 as filled_rows  -- code 1's two versions
    union all
    select 'Notes', 1  -- code 2's "Retired"; code 1's notes are blank (seed post-hook)
)

(select 'only found' as side, * from found except select 'only found', * from expected)
union all
(select 'only expected' as side, * from expected except select 'only expected', * from found)
