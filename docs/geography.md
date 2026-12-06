# Geography: census output areas

The hand-written model `models/geography/geography__output_area.sql` rebuilds ETL01's
`dbo.OutputArea` (from its `Publish.dbo_OutputArea` procedure) in schema `geography`, as
`geography.output_area` ([names](design.md#names-in-snowflake)). Geometry (boundaries and centroid
points) is not presented in Snowflake (owner, Dec 2026).

One row per census year, area type and code:

| `oa_type` | Area | 2001 | 2011 | 2021 |
|---|---|---|---|---|
| `O` | Output area | `OAs_December_2001_Boundaries_EW_BFE` | `OAs_December_2011_Boundaries_EW_BFE` | `OAs_December_2021_Boundaries_EW_BFE` |
| `L` | Lower layer super output area | `LSOA_FEB_2004` | `LSOA_2011` | `LSOA_DEC_2021_EW_BFE` |
| `M` | Middle layer super output area | `MSOA_AUG_2004` | `MSOA_2011` | `MSOA_DEC_2021_EW_BFE` |

Each boundary table (UKHD `Ordnance_Survey`, sources only) is joined, both ways, to its census's
population-weighted centroid table (`..._Population_Weighted_Centroids`) on the area's code, as
ETL01 did, so an area in either is listed; `has_boundary` and `has_population_weighted_centroid`
say which it is in. The name is the boundary table's, else the centroid table's; output areas,
which have none, are named by their code, as in ETL01.

MSOAs also get the House of Commons Library's names (`msoa_hcl_name`, and in Welsh
`msoa_hcl_name_welsh`) from UKHFD's `MSOA_Names.House_Of_Commons_Library_MSOA_Names_v3_SCD`
(the current version; v1 and v2 are discontinued), matched on code: an MSOA whose code didn't
change between censuses gets its name in each.

## Differences from ETL01

- No geometry: ETL01's `OAShape`, `GeoCentroid`, `PopCentroid` and the eastings, northings,
  latitudes and longitudes derived from them are left out.
- ETL01's procedure selected the areas but didn't fill `SK_OutputAreaParentID` (the OA to LSOA to
  MSOA links) or `TownsendScore`; neither is here. Surrogate keys are not carried over.
- The House of Commons Library names are new.
