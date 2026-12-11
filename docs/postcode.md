# Postcodes

The hand-written models in `models/postcode/` rebuild ETL01's `dbo.Postcode` and
`dbo.PartialPostcode` (its `ETL._Custom_Postcode` and `Publish.dbo_Postcode*` procedures) in
schema `postcode` ([names](design.md#names-in-snowflake)), from the ONS postcode file ODS
publishes, UKHFD's `ODS.Postcode_Grid_Refs_Eng_Wal_Sco_And_NI_SCD` (generated model
`ods__postcode_grid_refs_eng_wal_sco_and_ni`).

| Model | Table | One row per |
|---|---|---|
| `postcode__postcode` | `postcode.postcode` | Postcode, live or terminated |
| `postcode__partial_postcode` | `postcode.partial_postcode` | Postcode district (`AB1`) or sector (`AB1 2`) |
| `postcode__pseudo_postcode` | `postcode.pseudo_postcode` | Pseudo postcode, country or location, and list |

## Pseudo postcodes

Each postcode is given the pseudo postcode (`ZZ99 ...`) of its country, as ETL01 did. ETL01's
`Staged` postcode to pseudo postcode table was made by these rules from `dbo.Postcode` itself; it
was not loaded from a file. In order:

| Postcode or region code (`gor_code`) | Pseudo postcode |
|---|---|
| Starts `GY` (Guernsey) | `ZZ99 3EZ` |
| Starts `JE` (Jersey) | `ZZ99 3FZ` |
| Region `L99999999` (Channel Islands) | `ZZ99 3HZ` |
| Region `M99999999` (Isle of Man), or starts `IM` | `ZZ99 3BZ` |
| Region `N99999999` (Northern Ireland), or starts `BT` | `ZZ99 2WZ` |
| Region `S99999999` (Scotland) | `ZZ99 1WZ` |
| Region `W99999999` (Wales) | `ZZ99 3GZ` |
| Region starts `E` (England) | `ZZ99 3CZ` |
| Starts `ZZ99` (a pseudo postcode outside those regions) | Itself |

A postcode none of these fit takes the pseudo postcode of its district, if the district's
postcodes have only one, else that of its first two characters, if only one, else England's
(`ZZ99 3CZ`).

`postcode__pseudo_postcode` lists every pseudo postcode in UKHFD's three lists, each with the
country or location it stands for, the list it is from (`source_table`), and whether it is still
in UKHFD's latest load. A pseudo postcode can stand for several countries in the Commissioner
Assignment Method lists, and can be in more than one list.

| UKHFD table (generated model) | Holds |
|---|---|
| `ODS.Postcode_Country_Pseudo_Codes_SCD` (`ods__postcode_country_pseudo_codes`) | A pseudo postcode for each country or location (`Psuedo_Postcode`, `Countries_Locations`); UKHFD notes it "could only be pulled in manually", so it may not be updated regularly |
| `Commissioner_Assignment_Method.EU_Pseudo_Postcode_Lookup_SCD` (`commissioner_assignment_method__eu_pseudo_postcode_lookup`) | EU states and others with similar arrangements (NHS England's Commissioner Assignment Method guidance) |
| `Commissioner_Assignment_Method.Pseudo_Postcode_Non_EEA_Lookup_SCD` (`commissioner_assignment_method__pseudo_postcode_non_eea_lookup`) | Non-EEA countries with reciprocal arrangements |

The rule's pseudo postcodes are written into the model ([placeholders](placeholders.md)). A test
warns if `postcode__postcode` gives a pseudo postcode that is not in `postcode__pseudo_postcode`.

## Partial postcodes

A district is the postcode's first four characters without trailing spaces; a sector is the
district, a space and the first character of the inward code. Pseudo postcodes give their
district (`ZZ99`) only.

## Differences from ETL01

- 2021 output areas, LSOAs and MSOAs are added (ETL01 stopped at 2011).
- ETL01's `dbo.ElectoralWard` is not rebuilt: its source, `ODS.Ward_Health_Matrix_SCD`, has not
  been published since 2017 ([migration.md](migration.md#discontinued-tables-etl01-reads), open
  question Q26). Each postcode's current ward is `electoral_ward_or_division`.
- Keyed by postcode; surrogate keys and dates created and updated are not carried over.
