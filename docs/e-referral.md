# e-Referral (EBSX)

UKHD's e-Referral Service tables (`EBSX.EBSX03_Codified_Fields_SCD`,
`EBSX04_Organisations_SCD`, `EBSX05_Services_SCD`) are presented as they are by the generated
models in `models/ukhd/ebsx/` (schema `ukhd__ebsx`). ETL01's `Publish.E-Referral_*` procedures
also split them into one table per code list, and split their `|`-separated lists into rows.
The hand-written models in `models/e_referral/` do the same, in schema `e_referral`, named
without the model's `e_referral__` ([names](design.md#names-in-snowflake)).

## Code lists

EBSX03 holds every e-RS code list in one table; its `Usage` column says which list a code is in.
Each `e_referral__<list>` model (24: ETL01's 22, and `SEX` and `ADVICEAUTHORISATIONTYPE`, which
e-RS added since) is the current codes with one `Usage`, which its YAML names in
`config.meta.ebsx_usage`. Columns: `code`, `meaning`, `display`, `is_in_source` and
`effective_from`, as `ebsx__ebsx03_codified_fields` has them.

| Model | `Usage` | ETL01 |
|---|---|---|
| `e_referral__action` | `ACTION` | `E-Referral.Action` |
| `e_referral__additional_requirement_status` | `ADDITIONALREQUIREMENTSTATUS` | `E-Referral.AdditionalRequirementStatus` |
| `e_referral__additional_requirement_type` | `ADDITIONALREQUIREMENTTYPE` | `E-Referral.AdditionalRequirementType` |
| `e_referral__advice_close_reason` | `ADVICECLOSEREASON` | `E-Referral.AdviceCloseReason` |
| `e_referral__advice_authorisation_type` | `ADVICEAUTHORISATIONTYPE` | (new: not in ETL01) |
| `e_referral__advice_response_outcome` | `ADVICERESPONSEOUTCOME` | `E-Referral.AdviceResponseOutcome` |
| `e_referral__appointment_type` | `APPTTYPE` | `E-Referral.AppointmentType` |
| `e_referral__assessment_outcome` | `ASSESSOUTCOME` | `E-Referral.AssessmentOutcome` |
| `e_referral__cancel_reason` | `CANCELREASON` | `E-Referral.CancelReason` |
| `e_referral__clinic_type` | `CLINICTYPE` | `E-Referral.ClinicType` |
| `e_referral__communication_template_type` | `COMMUNICATIONTEMPLATETYPE` | `E-Referral.CommunicationTemplateType` |
| `e_referral__contact_reason` | `CONTACTREASON` | `E-Referral.ContactReason` |
| `e_referral__defer_to_provider_reason` | `DEFERTOPROVIDERREASON` | `E-Referral.DeferToProviderReason` |
| `e_referral__dna_reason` | `DNAREASON` | `E-Referral.DnaReason` |
| `e_referral__gender` | `GENDER` | `E-Referral.Gender` |
| `e_referral__organisation_role` | `ORGROLE` | `E-Referral.OrganisationRole` |
| `e_referral__position` | `POSITION` | `E-Referral.Position` |
| `e_referral__priority` | `PRIORITY` | `E-Referral.Priority` |
| `e_referral__rejection_reason` | `REJECTREASON` | `E-Referral.RejectionReason` |
| `e_referral__restrict_reason` | `RESTRICTREASON` | `E-Referral.RestrictReason` |
| `e_referral__sex` | `SEX` | (new: not in ETL01) |
| `e_referral__specialty` | `SPECIALTY` | `E-Referral.Specialty` |
| `e_referral__triage_outcome_type` | `TRIAGEOUTCOMETYPE` | `E-Referral.TriageOutcomeType` |
| `e_referral__worklist_removal_type` | `WORKLISTREMOVALTYPE` | `E-Referral.WorklistRemovalType` |

When e-RS adds a code list, the test `assert_e_referral__every_usage_has_a_model` warns with its
`Usage`. To present it: add `models/e_referral/e_referral__<list>.sql` (the one line
`{{ lds_reference.e_referral_codified() }}`) and its entry in `_e_referral__models.yml`, with
`config.meta.ebsx_usage`.

## Lists split into rows

| Model | From | ETL01 |
|---|---|---|
| `e_referral__organisation_organisation_role` | EBSX04 `Org_Role_Cd` | `E-Referral.OrganisationOrganisationRole` |
| `e_referral__service_clinic_type` | EBSX05 `Clinic_Type` | `E-Referral.ServiceClinicType` |
| `e_referral__service_polling_day_of_week` | EBSX05 `Polling_Days_Of_Week` | `E-Referral.ServicePollingDayOfWeek` |

One row per record and distinct item, from each record's current version; items are trimmed and
empty ones dropped. The macro `split_list` does this on Snowflake (`split_to_table`) and DuckDB
(`string_split`).

## Differences from ETL01

- ETL01's `E-Referral.Organisation` and `E-Referral.Service` were the current versions of EBSX04
  and EBSX05 less their lists: they are `ukhd__ebsx.ebsx04_organisations` and
  `ukhd__ebsx.ebsx05_services`, which keep the lists too.
- Surrogate keys are not carried over: `e_referral__organisation_organisation_role` has the
  organisation's ODS code (`org_code`) in place of `SK_OrganisationID`.
- ETL01 checked each list item against a pattern (three digits for roles, digits for clinic types
  and days) but kept items that failed it; so does this, without the check.
- ETL01's merges never deleted codes, so codes gone from e-RS stayed. Here they stay too, as
  UKHD keeps them, with `is_in_source` false.
