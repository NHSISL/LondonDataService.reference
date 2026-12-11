# Feature improvements

Work to add or improve functionality: what each would do, what is agreed and what is still
to decide. Questions about how existing features behave are in [open-questions.md](open-questions.md).
When an improvement is built, move it to "Done" with where it is documented.

| ID | Improvement | Status |
|---|---|---|
| F1 | [Cover every ETL01 Dictionary product](#f1-cover-every-etl01-dictionary-product) | Waiting for the list of ETL01's products |
| F2 | [Reference products next to the datasets that use them](#f2-reference-products-next-to-the-datasets-that-use-them) | Approach agreed; not started |

## F1: Cover every ETL01 Dictionary product

Confirm that every product the ETL01 Dictionary service publishes has a model here, or a recorded
reason why not, and add the missing ones from UKHFD sources.

[migration.md](migration.md) maps the ETL01 models rebuilt so far and lists the UKHFD tables ETL01
*reads* (its dependency map). There is no list of the products ETL01 *publishes*, so coverage
can't be checked yet.

Plan:

1. Get the names of ETL01's published objects: `INFORMATION_SCHEMA.TABLES` and `VIEWS` from each
   Dictionary database (names only, no rows, so they can be committed).
2. A machine-readable map (say `config/etl01_map.yml`) gives each object its model, "not rebuilt"
   with the question that decides it, or "to build"; a test fails when an object is unmapped.
   This answers Q13.
3. Add the missing products: entries in `config/ukhd.yml` for plain tables, hand-written models
   where ETL01 cleaned or combined data.

Depends on: Q4 (the 31 UKHD tables without SCD columns), Q13 (the map itself), Q14 (the
discontinued tables) in [open-questions.md](open-questions.md).

## F2: Reference products next to the datasets that use them

A dataset database (`data_store…`, made by `lds.core.engine`) is shared as one package. Datasets
such as SUS admitted patient care hold many coded columns, and the lookups that decode them should
be in the same package, without copying the reference data into each database.

Agreed (December 2026):

- **Secure views, not clones.** A view over the reference table is always current, needs no
  rebuild after a reference deploy, and keeps its grants. Clones are snapshots that would need
  re-making after every deploy, and Snowflake can't clone a single view.
- **The engine makes the views; this service publishes its products.** The engine owns the dataset
  databases, knows from each dataset's manifest which lookups it needs, and generates the grants
  and shares. This service doesn't know its consumers, so a new dataset needs no reference
  release. The share stays out of this repository.
- **`select *` is fine.** The reference data is public, so a new column reaching every share is
  not a disclosure risk.

What this service provides:

1. **A machine-readable catalogue of products,** generated from the dbt models: for each product
   its name, schema, key, columns with types, and description. The engine checks manifests
   against it, so a lookup or column that doesn't exist fails before deploy.
2. **A stability promise:** no product is renamed, and no column dropped, renamed or retyped,
   without a deprecation period and a CHANGELOG entry. CI compares the catalogue with the last
   release to catch a breaking change. Adding a product or a column is not breaking.
3. **A read role:** a database role in the reference database, granted to the engine's roles, so
   the engine's views can read it. The reference database's name lives in the engine's
   environment files, not in either repository's code.

For the engine's design (its repository decides these):

- A share holding views over another database needs `REFERENCE_USAGE` on that database, and both
  must be in the same account. Test and UAT are interim databases in the development account
  (Q20), so check that the pattern works there.
- Snowflake fixes a `select *` view's columns when the view is created: a new reference column
  appears only when the view is re-created, and a dropped one breaks it. Re-creating the views on
  each engine deploy (keeping their grants) handles additions; the stability promise covers
  drops.

Still to decide:

- The catalogue's format and where the engine reads it from (a file in a release, or a table in the
  reference database).
- The length of the deprecation period.
- The read role's name and who grants it in each environment.

## Done

None yet.
