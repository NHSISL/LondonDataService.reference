# The organisation tree

Hand-written models in `models/organisation/` rebuild ETL01's organisation tables over UKHFD's
`ODS_API` schema, keyed by ODS code. Each is a table in schema `organisation`, named without the
model's `organisation__`: `organisation__edge` is `organisation.edge`
([names](design.md#names-in-snowflake)). ETL01's surrogate keys (`SK_*`) are
deliberately not carried over: every model joins on the codes ODS gives.

| Model | ETL01 | What it holds |
|---|---|---|
| `organisation__role` | `dbo.OrganisationRole` | Each organisation's roles, with their legal and operational periods |
| `organisation__relationship` | `dbo.OrganisationRelationship` | Each organisation's relationships to other organisations ODS knows |
| `organisation__successor` | `dbo.OrganisationSuccessor` | Successions, with the final successor |
| `organisation__grouping` | part of `dbo_Organisation` | Each organisation's authority, parent and region |
| `organisation__organisation` | `dbo.Organisation` | One row per organisation: name, address, primary role, dates, grouping |
| `organisation__practice` | `dbo.OrganisationMatrixPractice`, `dbo.PracticeMatrix` | One row per practice: status (dormant too), roles, geography, network, commissioner, authority, region |
| `organisation__edge` | `#StageOrganisationEdge` in `dbo_OrganisationDescendent` | The tree's links |
| `organisation__descendent` | `dbo.OrganisationDescendent` | Every path down the tree, with its period |
| `organisation__dissemination_descendent` | `NELCSU.OrganisationDisseminationDescendent` | The descendents of London's anchor organisations |

All of them read each organisation's latest ODS record (`ods_api__organisation`, the current model
of `ODS_API.Organisation_SCD`) and the `ODS_API` tables joined to it by `register_id`. They are
rebuilt in full on each run: ETL01's merges deleted rows that were gone from the source, so a
rebuilt table holds the same.

## Inputs maintained by LDS

Seeds in `seeds/lookups/` ([design.md](design.md#lookups-seeds)):

- `lookups__organisation_relationship_mapping`: which relationships give an organisation's
  authority, parent and region (`organisation__grouping`).
- `lookups__organisation_tree_rule`: the rules that shape the tree (below).
- `lookups__hosted_provider`: hosting links (`HO1`).
- `lookups__organisation_role_group`: the `provider` roles (`is_provider`).
- `lookups__dissemination_anchor`: the organisations `organisation__dissemination_descendent`
  lists descendents of.
- `lookups__practice_role`: the primary roles that make an organisation a practice
  (`organisation__practice`).
- `lookups__organisation_status`: what the status codes of ODS's practice files mean.

## Practices (`organisation__practice`)

One row per organisation whose primary role is in `lookups__practice_role`: RO177 (prescribing
cost centre: GP practices and other prescribing units in England and Wales), RO227 (Scottish GP
practice) and RO315 (Northern Irish GP practice). `is_gp_practice` tells GP practices from the
other prescribing cost centres.

- **Status.** `status` is the ODS API's `Active` or `Inactive`, which has no dormant state.
  ODS's practice files (epraccur and the others, which UKHFD combines in
  `ODS.All_GP_and_GDP_Practices_SCD`) give ACTIVE, INACTIVE or DORMANT in rows from the current
  files, and A, C, D or P in legacy rows (the closed practices, and Scotland's discontinued file).
  `practice_status` spells either out (`lookups__organisation_status`) and `is_dormant` is true
  for both forms of dormant. Legacy rows aren't updated: some Scottish practices the ODS API gives
  as inactive are still A there (Dec 2026).
- **Hierarchy.** `organisation__grouping` gives each practice's primary care network (N),
  commissioner (P), authority (A) and region (R): of the relationships
  `lookups__organisation_relationship_mapping` lists for the practice's role, the latest. Type N
  is new (RE8 "is partner to" a primary care network, RO272), not ETL01's.
- **Closed commissioners.** The commissioner is followed to its final successor
  (`organisation_code_commissioner_current`), and the authority and region are the current
  commissioner's (else the practice's own), so a practice last commissioned by a CCG that closed
  still has a current ICB and region.
- **Outside England.** From the active relationships of practices in each country (Dec 2026), the
  mapping adds:

  | Country | Practice role | Commissioner | Authority | Region |
  |---|---|---|---|---|
  | Wales | RO177 | RE4 to the local health board (RO142) | the local health board | the local health board's RE5 to RO185 |
  | Scotland | RO227 | RE5 to the health board (RO190) | none | none |
  | Northern Ireland | RO315 | RE4 to the local commissioning group (RO155) | none | none |

  ETL01 had none of these rows. Practices in the Channel Islands and the Isle of Man (RE5 to a
  government department, RO126) have no hierarchy. Open points are in Q44.
- **Geography.** The practice's postcode matched to `postcode__postcode` ignoring spaces, with
  2021 output areas and their names from `geography__output_area`.

Test: `assert_organisation__practice` (an active practice, a dormant one whose commissioner
closed, a Scottish one with its health board, and a Welsh one with its local health board and region).

## The links (`organisation__edge`)

Each link places a child organisation under a parent for a period:

- **ODS relationships**, typed by ODS `Rel_Id` (RE4 "is commissioned by", RE6 "is operated by" and
  so on), over the earliest start and latest end of the relationship's legal and operational
  periods; open where ODS gives no date.
- **Successions** (`SU1`): an organisation under its final successor, for all time, so the
  successor inherits its history. ODS spells a succession's type in either case (`predecessor`
  as well as `Predecessor`); `successor_type` is always `Successor` or `Predecessor`, so a link
  in lower case is followed too (ETL01's SQL Server compared without case).
- **Hosting** (`HO1`): a hosted provider under its host commissioner, for the hosting period.

Links are merged per child, parent and type (earliest start, latest end). Rules in
`lookups__organisation_tree_rule` (each row is one rule):

| Rule | Effect | ETL01's rules |
|---|---|---|
| `exclude_relationship` | No link of the relationship | RE9 (financial) |
| `keep_relationship_between_roles` | Links of the relationship only where both organisations have one of the listed roles | RE5 (geography) only between ICBs (RO261) and sub-ICB locations (RO98) |
| `exclude_relationship_to_role` | No link of the relationship to a parent with the role | RE8 (is partner to) an ICB (RO261) |
| `exclude_organisation_with_role` | An organisation with the role (primary or not) is never a child | Sub-ICB reporting entities (RO327) |
| `stop_descent_from_role` | No descent through the relationship below an organisation with the role | RE5 below a pathology lab (RO173) |
| `alternate_code_role` | An organisation with the primary role gets an `ALT` child, its code + 00, unless that code exists | Sub-ICB locations (RO98), PCTs (RO179), NHS trusts (RO197) |

## The paths (`organisation__descendent`)

Every organisation that is a parent in some link is a root, and its own descendent at depth 0
(`SELF`). Walking down, each descendent's children are added at the next depth; nothing is walked
below an `ALT` node, and a path that would return to an organisation already on it is not
followed (ETL01 would have failed on such a loop). `path` spells the route:
`[QZZ]-<-{RE5}-<-[99A]-<-{RE4}-<-[Z00001]`.

The path's period narrows as it goes, as ETL01's did: a link starting inside the path's period
moves its start; a link ending inside it moves its end. A link wholly outside the path's period
leaves it as it was (open question Q17).

## Where it differs from ETL01

- **Keys**: ODS codes only; no surrogate keys.
- **Final successor**: followed to the end of the chain. ETL01's update matched only the first
  step of each chain, so its `FinalSuccessor` was always the immediate successor (Q16, decided:
  follow the chain).
- **Organisations**: those in `ODS_API.Organisation_SCD`, with the primary role from `ODS_API.Role`.
  ETL01 read `Dictionary_SCD.dbo.Organisation`, which these models don't reproduce (Q18).
- **Grouping**: a relationship's dates are read for its own ODS record (`register_id`); ETL01 read
  them across every record of the relationship.
- **Open dates**: the tree's open start and end are the configured `lds_reference_open_start` and
  `lds_reference_open_end` (1900-01-01 and 9999-12-31 where those are null).

## Tests

`integration_tests/` builds these models over a small synthetic ODS network (`seeds/ukhfd/ODS_API/`)
that exercises every rule, a succession chain, hosting and `ALT` nodes, and compares each model
with its expected rows (`seeds/expected/expected_organisation__*.csv`). The synthetic hosted
provider list and anchors in `integration_tests/seeds/organisation/` stand in for the real ones.

The integration project configures the `ODS_API` tables as sources only and builds this project's
own `ods_api__concept` and `ods_api__organisation` over them (dbt allows one model of each name),
so the synthetic tables must keep the real tables' column names: after a refresh changes those
models' columns, change the synthetic tables to match.
