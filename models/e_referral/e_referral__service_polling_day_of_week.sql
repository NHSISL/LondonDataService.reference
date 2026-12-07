{#- Each e-Referral service's polling days, from EBSX05's `|`-separated list: docs/e-referral.md. -#}
{{ lds_reference.split_list(ref('ebsx__ebsx05_services'), ['service_id'], 'polling_days_of_week', 'polling_day_of_week') }}
