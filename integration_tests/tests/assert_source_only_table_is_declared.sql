-- A source-only table (`model: false`) is declared with its columns, so hand-written models
-- can read it. Fails with any row whose columns don't come through.
select register_id
from {{ source('ukhd__example_api', 'dim_Example_Link') }}
where "TargetExtension" is null or derived is null
