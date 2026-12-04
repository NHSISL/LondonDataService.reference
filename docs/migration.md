# Migrating from the ETL01 Dictionary service

The Dictionary service runs on SQL Server on a VM (ETL01). It reads UKHD tables, turns them into
current-version (SCD1) tables, and in places cleans, unions and fans them out. Its organisation
tree is copied to Synapse, where the engine (`lds.core.engine`) reads it. This project replaces it
in Snowflake.

## What ETL01 reads

ETL01's dependency map lists 143 UKHFD objects. ETL01 names a UKHFD schema `UKHD_<Schema>`; in the
share it is `<Schema>`, and the table is `dim_<Table>`.

| Group | Count | Handled by | Status |
|---|---|---|---|
| UKHD `_SCD` tables | 104 | The generator: listed in `config/ukhd.yml` | Configured; metadata not yet refreshed |
| UKHD tables without SCD columns (Ordnance Survey output areas, LSOAs and MSOAs; OPCS-4; ICD-10; PbR and HRG; GP membership; CQC specialisms) | 31 | Pass-through models (to build) | Q4 |
| `ODS_API` | 8 | Hand-written models outside the generator | Q5 |

The 31 tables without SCD columns:
`CQC.Locations_LinkTable_Specialisms`, `ICD10.Codes_And_Titles_And_MetaData`,
`ODS.GP_Practices_Membership`, `ODS.GPs_Membership`, `OPCS4.Codes_And_Titles`, `OPCS4.Meta_Data`,
`OPCS4.OPCS4_Chapter`, `PbR.APC_and_OPROC`, `PbR.HRG4_Chapter`, `PbR.HRG4_SubChapter`,
`PbR_v2.APC_and_OPROC`, `PbR_v2.Maternity_Prices_Delivery_Phase_6_Level`,
`PbR_v2.Maternity_Prices_Mapping_HRGs_To_6_Payment_Levels`, and 18 `Ordnance_Survey` tables
(`LSOA_2011`, `LSOA_DEC_2021_EW_BFE`, `LSOA_FEB_2004`, `MSOA_2011`, `MSOA_AUG_2004`,
`MSOA_DEC_2021_EW_BFE`, the 2001, 2011 and 2021 population-weighted centroids of LSOAs, MSOAs and
OAs, and the 2001, 2011 and 2021 OA boundaries).

The `ODS_API` objects: `Concept_SCD`, `Organisation_Date`, `Organisation_SCD`, `Rel`, `Rel_Date`,
`Role`, `Role_Date`, `Succ`.

## Still to do

- Refresh the metadata for the 104 configured tables and generate their models
  (`docs/adding-a-table.md`, steps 3 to 7).
- Map each ETL01 output table to its new model, so consumers can move (Q13).
- Rebuild ETL01's cleaning, union and fan-out steps as models on top of the generated ones, starting
  with the organisation tree the engine needs.
