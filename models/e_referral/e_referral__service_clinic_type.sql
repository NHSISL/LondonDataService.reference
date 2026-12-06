{#- Each e-Referral service's clinic types, from EBSX05's `|`-separated list: docs/e-referral.md. -#}
{{ lds_reference.split_list(ref('ebsx__ebsx05_services'), ['service_id'], 'clinic_type', 'clinic_type') }}
