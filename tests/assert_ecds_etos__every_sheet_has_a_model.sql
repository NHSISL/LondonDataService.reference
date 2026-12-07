{#-
    Warns for each sheet of the latest ECDS Technical Output Specification that no ecds_etos
    model presents (config.meta.etos_sheet ends its name), so a sheet the specification adds is
    noticed: add a model for it (docs/ecds-etos.md).
-#}
{{ config(severity='warn') }}
{%- set sheets = [] -%}
{%- for node in graph.nodes.values() if node.resource_type == 'model' and node.config.meta.get('etos_sheet') -%}
    {%- do sheets.append(node.config.meta['etos_sheet'] | upper) -%}
{%- endfor %}
select sheet_name, count(*) as row_count
from {{ ref('ecds_etos__code_set') }}
where true
{%- for sheet in sheets %}
    and upper(sheet_name) not like '%{{ sheet }}'
{%- endfor %}
group by sheet_name
