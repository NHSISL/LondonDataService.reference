# Environments

Where lds.reference is built, how code reaches each environment, and how to set an environment up
in Snowflake. Account-specific names (accounts, databases, roles, warehouses) are never committed:
they come from environment variables ([configuration.md](configuration.md#environment-variables))
and the Azure DevOps variable groups.

## The four environments

| Target | Purpose | Who builds it | When | Schemas |
|---|---|---|---|---|
| `dev` | Each engineer's own work, in their own database ([below](#engineers-own-databases)). Consumers can build their own copy the same way in their own account | You, signed in as yourself | Whenever you run dbt | `ukhd__ods`, ... |
| `test` | Internal test: does the code build and pass its tests against the real share? | The pipeline's service user | Each merge to `main` | `ukhd__ods`, ... |
| `uat` | User acceptance: consumers look at amended logic before it goes live | The pipeline's service user | Each release tag (`vX.Y.Z`) | `ukhd__ods`, ... |
| `prod` | What consumers use | The pipeline's service user | The same tag, once approved | `ukhd__ods`, ... |

Each target is an output in [`profiles/profiles.yml`](../profiles/profiles.yml), and every value
in it comes from the environment, so moving an environment to another account or database changes
variables, not code.

### Schema names

[`macros/generate_schema_name.sql`](../macros/generate_schema_name.sql) names schemas.
Every target uses each model's schema as it is: `ukhd__<schema>` (one per UKHD schema),
`organisation`, `lookups` ([design.md](design.md#names-in-snowflake)). Every
environment, dev included, has the same schemas, so a query works in all of them; engineers are
kept apart by having a database each, not by schema names.

**Prefixed schemas (opt-in):** engineers who share one database instead can set
`LDS_REFERENCE_PREFIX_SCHEMAS=true` in `.env`. Their `dev` schemas are then prefixed with the
target schema: `dbt_<user>_ukhd__ods`, where `<user>` is `SNOWFLAKE_USER` in lower case with `.`, `@`
and `-` made `_` (set `LDS_REFERENCE_SCHEMA` for another prefix). Deployed targets (`test`, `uat`,
`prod`: the var `lds_reference_deployed_targets`) are never prefixed, whatever the setting.

### Engineers' own databases

Each engineer builds in a database of their own in the development account, named
`<database>_<initials>`:

1. Someone who can create databases (`SYSADMIN`) clones a database **in the development
   account**: another engineer's, or the interim test database. A clone can't be made across
   accounts, so prod (and test and UAT, once they have accounts of their own) can't be cloned
   from: they would need replication or a share first. Start from an empty database instead.
   `CREATE DATABASE <database>_<initials> CLONE <database>;`
2. Set `LDS_REFERENCE_DATABASE` in your `.env` to the clone, and load `.env` again.
3. Check it: `dbt run-operation check_environment`. A clone keeps the grants on the schemas and
   tables inside it, but not those on the database itself, and its database roles may not be
   granted to your role. If the check says so, run the setup for the clone, using the dev
   warehouse:
   `scripts/snowflake-setup.sh --database <database>_<initials> --warehouse <dev warehouse> --writer-role <your role>`.
4. **Owners.** A clone also keeps its schemas' and tables' owners. dbt replaces a table by making
   it again, which needs the table's owner's role, and `USAGE` and `CREATE TABLE` on its schema
   (a schema's owner has those). The setup grants `CREATE SCHEMA` and reading, not these.
   Engineers who all use one role (as now) own each other's objects, so there is nothing to do.
   Otherwise the check reports each model's table that is owned by a role you don't have (and
   warns about seeds and schemas): either drop those tables (or their schemas), and the build makes them again (it takes
   about a minute), or, as `SECURITYADMIN`, give them to your role, with the schema or the
   privileges on it:
   ```sql
   GRANT OWNERSHIP ON ALL TABLES IN SCHEMA <clone>.<schema> TO ROLE <your role> COPY CURRENT GRANTS;
   GRANT OWNERSHIP ON SCHEMA <clone>.<schema> TO ROLE <your role> COPY CURRENT GRANTS;
   -- or, to leave the schema with its owner:
   GRANT USAGE, CREATE TABLE ON SCHEMA <clone>.<schema> TO ROLE <your role>;
   ```
5. Build: `dbt build --profiles-dir profiles`.

Things to know:

- **What you clone is what you start with.** A colleague's database may hold their unmerged work,
  and tables of models that no longer exist. A full build takes about a minute, so build after
  cloning, or start from an empty database.
- **Tables dbt no longer makes stay.** dbt doesn't drop the table of a model that was removed
  (as `ods__sh_as_it_clusters_go_rs` was); drop it yourself, or empty the schemas and build again.
- **Clean up.** A clone costs nothing at first, but its storage grows as it changes: drop the
  databases of engineers who have left.

### Consumers' own builds

Consumers have the UKHFD share mounted in their own accounts, so they can build lds.reference
there: clone the repository, fill in `.env` with their own account, database and role, and run
`dbt build --profiles-dir profiles` (the `dev` target). Whether consumers should instead read our
`prod` (a share or listing from the prod account) is open question Q2.

## Accounts

The plan is **one Snowflake account per environment**, with the database named the same in
each. Today there are only two accounts (a development account and prod), so until test and UAT
accounts exist (open question Q20) the interim arrangement is:

| Target | Plan | Interim |
|---|---|---|
| `dev` | Development account, the database | The same |
| `test` | Test account, the database | Development account, a second database: the name with `_TEST` |
| `uat` | UAT account, the database | Development account, a third database: the name with `_UAT` |
| `prod` | Prod account, the database | The same |

In the interim each environment still has its own database, warehouse and roles, so test and UAT
builds don't touch engineers' work and their cost shows separately. What the interim doesn't give:
account-level separation (account administrators, network policies and resource limits are
shared with dev), and consumers in other accounts can't read UAT without a share from the
development account.

### Moving test or UAT to its own account

Nothing in the repository changes:

1. In the new account, mount the UKHFD share, and run the setup SQL below with the database's
   plain name (no `_TEST` / `_UAT`) and the environment's service user's role as the writer.
2. Create the service user there with key-pair authentication, and put its key in the
   environment's Azure DevOps secure file.
3. Change the environment's Azure DevOps variable group: `SNOWFLAKE_ACCOUNT` and
   `LDS_REFERENCE_DATABASE` (and the role, user and warehouse if their names changed).
4. Run the pipeline for that environment and check the build.
5. Tell UAT users the new account, then drop the interim database and warehouse from the
   development account.

## Setting up an environment in Snowflake

[`scripts/snowflake-setup.sh`](../scripts/snowflake-setup.sh) prints the SQL for one
environment; it never connects. Review the SQL, then run it in Snowsight or SnowSQL as a user who
can use `SYSADMIN` and `SECURITYADMIN`. It is safe to run again.

For the environment your `.env` describes (your dev database), load `.env` and give no names:
the database is `LDS_REFERENCE_DATABASE` and the writer is `SNOWFLAKE_ROLE`.

```bash
scripts/snowflake-setup.sh > exports/setup.sql
```

For any other environment, name it. `.env`'s role is then never used, so a dev role can't be
made a test or UAT writer by accident:

```bash
scripts/snowflake-setup.sh --database <database> \
    --writer-role <role that builds> [--reader-role <role that reads>]... \
    [--warehouse-size SIZE] [--warehouse <name>] [--ukhfd-database UKHFD] > exports/setup.sql
```

The first line of the SQL repeats every choice, so you can make it again.

It makes:

| Object | Owner | What it's for |
|---|---|---|
| The database | `SYSADMIN` | The models; dbt creates its schemas |
| A warehouse, `<database>_WH_<size>` (`XSMALL` by default, so `_WH_XS`; suspends after 60 s) | `SYSADMIN` | Builds; `USAGE` and `MONITOR` for writers, `USAGE` for readers |
| Database role `<database>.READER` | `SYSADMIN` | `USAGE` on the database and every schema, `SELECT` on every table and view, now and in future |
| Database role `<database>.WRITER` | `SYSADMIN` | `READER`, plus `CREATE SCHEMA` (dbt's role then owns the schemas and tables it creates) |

Each `--writer-role` is granted `WRITER`; each `--reader-role` `READER`. Future grants are made
as `SECURITYADMIN` (they need `MANAGE GRANTS`). `--ukhfd-database` adds
`GRANT IMPORTED PRIVILEGES` on the share to each writer role, as `ACCOUNTADMIN`; leave it out if
the roles can already read the share.

**Warehouse names carry their size.** To build on a bigger warehouse, make a new one (run the
script with `--warehouse-size`, e.g. `SMALL` makes `<database>_WH_S`) and change
`SNOWFLAKE_WAREHOUSE`; don't resize the existing one, or its name stops being true. Sizes are
shortened as Snowflake's are: `XS`, `S`, `M`, `L`, `XL`, `2XL`, ... `--warehouse` names a
warehouse that doesn't follow this. If your `.env`'s `SNOWFLAKE_WAREHOUSE` differs from the one
the script makes, it says so.

For the interim test and UAT databases in the development account, use a service role as the
writer (created by your administrators: Q20) and, if engineers should see those builds, the
engineers' role as a reader.

### Checking an environment

```bash
dbt run-operation check_environment [--target <target>]
```

[`macros/check_environment.sql`](../macros/check_environment.sql) checks, as the target's role
and without changing anything, that:

- the role can use the warehouse and the database;
- the database has the `READER` and `WRITER` database roles, and the role has `WRITER`;
- the models' tables that already exist are owned by a role it has, an account role or a
  database role: dbt replaces them by making them again, which it can't do otherwise (a clone
  keeps its owners). Two cases are warnings, not problems, because what they need is grants the
  check can't see: a schema another role owns (the build needs `USAGE` and `CREATE TABLE` on
  it), and a seed another role owns (the build reloads it with `TRUNCATE` and `INSERT`; only
  `--full-refresh`, or a change to its columns, needs its owner);
- the role can see the UKHFD share (`ukhfd_database`), with its `Release_Details` schema.

It also says which schemas the models build in. It lists every problem it finds, then fails if
there were any. `scripts/deploy.sh` runs it before every `test`, `uat` and `prod` build. It
doesn't check the future grants (seeing them needs more than the build role has).

## Deployment

```bash
scripts/deploy.sh --target dev|test|uat|prod [--dry-run]
```

[`scripts/deploy.sh`](../scripts/deploy.sh) checks the variables the target needs (deployed
targets also need `SNOWFLAKE_PRIVATE_KEY_PATH`), checks the generated models are current
(`lds-reference generate --check`), checks a deployed environment (`check_environment`, above)
and runs `dbt build --target <target>`: seeds, models and their tests. `--dry-run` parses the project and lists `database.schema.table` (the table's name, dbt's alias) of everything it would
build, without connecting, so placeholder values for the variables are enough.

[`azure-pipelines.yml`](../azure-pipelines.yml) runs it (each stage is
[`.azure-pipelines/deploy-stage.yml`](../.azure-pipelines/deploy-stage.yml)):

- **Pull requests:** not run. GitHub Actions checks them with no secrets and no Snowflake access.
- **Merge to `main`:** `test`.
- **Tag `vX.Y.Z`:** `uat`, then `prod`. Prod is a deployment to an Azure DevOps environment: set
  its approvals there, so prod waits until someone approves.

Each stage reads one variable group (`SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`, `SNOWFLAKE_ROLE`,
`SNOWFLAKE_WAREHOUSE`, `LDS_REFERENCE_DATABASE`, and the secret `SNOWFLAKE_PRIVATE_KEY_PASSPHRASE`)
and one secure file (the service user's private key). Their names in the pipeline start `TBC_`
until they are created ([placeholders.md](placeholders.md)); give the pipeline permission to use
them. Moving to GitHub Actions later means the same script with GitHub environments and secrets.

The pipeline deploys on change; it doesn't rebuild on a schedule when UKHFD publishes a release
(open question Q11).
