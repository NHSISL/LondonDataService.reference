# Adding a table

You need read access to the UKHFD share. Only add tables someone will use.

1. **Find the table** in `UKHFD."Release_Details"."All_Available_Tables"`: note its `Table_Schema`
   and `Table_Name`, and read its `Licence` and `Licence_Notes`. If `Licence_Even_More_Care_Reqd`
   is true, ask before adding it (open question Q8).
2. **Add an entry** to `config/ukhd.yml` under `tables`, keeping the list in order:
   ```yaml
     - { schema: Data_Dictionary, table: Treatment_Function_Code_SCD }
   ```
   Add `history: true` if you need every version. For a table you will write your own models
   over (such as the `ODS_API` objects), add `model: false`: it gets a source, with its columns,
   and no generated model. If refresh reports no row in `SCD_Business_Key_Columns`, find the key
   with the table's owner and add `business_key: [<column>]`.
3. **Refresh the metadata** (rewrites `metadata/ukhd.json` for every configured table):
   ```bash
   lds-reference refresh
   ```
   Without a direct connection, export the six views to CSV files with the views' own column
   names (`All_Available_Tables.csv`, `SCD_Business_Key_Columns.csv`,
   `ComputedColumnDefinitions.csv`, `Data_Dictionary_Table_Name_Changes.csv`,
   `Discontinued_Tables.csv`, and `COLUMNS.csv`
   from `UKHFD.INFORMATION_SCHEMA.COLUMNS` with `TABLE_SCHEMA, TABLE_NAME, COLUMN_NAME,
   ORDINAL_POSITION, DATA_TYPE`) into `exports/` (ignored by git) and run
   `lds-reference refresh --from-csv exports`.
4. **Generate** the models:
   ```bash
   lds-reference generate
   ```
   If it refuses (a reserved or clashing column name, a renamed or discontinued table), the message
   says what to change: usually a `column_renames` entry. A discontinued table is refused unless
   you add `is_kept_on_discontinue: true` to its entry, deliberately: it is no longer updated.
5. **Describe what you know.** Columns without a description say "Not yet described". Add
   descriptions of recurring columns to `config/column_descriptions.yml` and generate again.
6. **Build and test** the new models: `dbt build --profiles-dir profiles -s <model>+`.
7. **Commit** the config, `metadata/ukhd.json` and the generated files together, with a
   `CHANGELOG.md` entry.
