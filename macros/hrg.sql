{#-
    Macros for models/hrg/ (docs/hrg.md#financial-years-of-maternity-files).
-#}

{#- Whether the `count` characters of `text` from `start` are all digits. -#}
{% macro hrg_is_digits(text, start, count=1) -%}
    ({%- for i in range(count) -%}
        substr({{ text }}, {{ start }} + {{ i }}, 1) between '0' and '9'{% if not loop.last %} and {% endif %}
    {%- endfor -%})
{%- endmacro %}

{#- Whether the character of `text` at `at` is not a digit (or is before the start). -#}
{% macro hrg_is_not_digit(text, at) -%}
    ({{ at }} < 1 or not {{ lds_reference.hrg_is_digits(text, at) }})
{%- endmacro %}

{#- Whether the two digits of `text` at `second` are those at `first` plus one (`19`, `20`). -#}
{% macro hrg_is_next_year(text, first, second) -%}
    mod(try_cast(substr({{ text }}, {{ first }}, 2) as integer) + 1, 100)
        = try_cast(substr({{ text }}, {{ second }}, 2) as integer)
{%- endmacro %}

{#-
    The year a financial year starts in, if `text` holds one at `position`, by `form`:
    `yyyy-yy` (`2021-22` or `2021_22`), `yy-yy` (`21-22`, `21_22`) or `yyyy` (`2122`: 2021-22).
    Not inside a longer run of digits, and the second year must follow the first, so timestamps,
    reference numbers (`PRN01234`) and `23-25` (a two-year scheme) give none.
-#}
{% macro hrg_financial_year_start(text, position, form) -%}
    {%- set p = position -%}
    {%- if form == 'yyyy-yy' -%}
    case
        when {{ lds_reference.hrg_is_digits(text, p, 4) }}
            and substr({{ text }}, {{ p }} + 4, 1) in ('-', '_')
            and {{ lds_reference.hrg_is_digits(text, p ~ ' + 5', 2) }}
            and {{ lds_reference.hrg_is_not_digit(text, p ~ ' - 1') }}
            and {{ lds_reference.hrg_is_not_digit(text, p ~ ' + 7') }}
            and {{ lds_reference.hrg_is_next_year(text, p ~ ' + 2', p ~ ' + 5') }}
            then try_cast(substr({{ text }}, {{ p }}, 4) as integer)
    end
    {%- elif form == 'yy-yy' -%}
    case
        when {{ lds_reference.hrg_is_digits(text, p, 2) }}
            and substr({{ text }}, {{ p }} + 2, 1) in ('-', '_')
            and {{ lds_reference.hrg_is_digits(text, p ~ ' + 3', 2) }}
            and {{ lds_reference.hrg_is_not_digit(text, p ~ ' - 1') }}
            and {{ lds_reference.hrg_is_not_digit(text, p ~ ' + 5') }}
            and {{ lds_reference.hrg_is_next_year(text, p, p ~ ' + 3') }}
            then 2000 + try_cast(substr({{ text }}, {{ p }}, 2) as integer)
    end
    {%- elif form == 'yyyy' -%}
    case
        when {{ lds_reference.hrg_is_digits(text, p, 4) }}
            and {{ lds_reference.hrg_is_not_digit(text, p ~ ' - 1') }}
            and {{ lds_reference.hrg_is_not_digit(text, p ~ ' + 4') }}
            and {{ lds_reference.hrg_is_next_year(text, p, p ~ ' + 2') }}
            then 2000 + try_cast(substr({{ text }}, {{ p }}, 2) as integer)
    end
    {%- else -%}
    {{ exceptions.raise_compiler_error("hrg_financial_year_start: unknown form " ~ form) }}
    {%- endif -%}
{%- endmacro %}
