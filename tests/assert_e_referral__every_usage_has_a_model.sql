{#-
    Warns for each `Usage` in UKHD's EBSX03 codified fields that no e_referral model presents
    (config.meta.ebsx_usage), so a code list e-RS adds is noticed: add a model for it
    (docs/e-referral.md).
-#}
{{ config(severity='warn') }}
{%- set presented = [] -%}
{%- for node in graph.nodes.values() if node.resource_type == 'model' and node.config.meta.get('ebsx_usage') -%}
    {%- do presented.append(node.config.meta['ebsx_usage']) -%}
{%- endfor %}
select usage, count(*) as code_count
from {{ ref('ebsx__ebsx03_codified_fields') }}
where usage not in ('{{ presented | join("', '") }}')
group by usage
