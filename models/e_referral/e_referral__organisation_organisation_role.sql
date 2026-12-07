{#- Each e-Referral organisation's roles, from EBSX04's `|`-separated list: docs/e-referral.md. -#}
{{ lds_reference.split_list(ref('ebsx__ebsx04_organisations'), ['org_id', 'org_code'], 'org_role_cd', 'role_code') }}
