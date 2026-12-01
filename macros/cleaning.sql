{#
    Macros de nettoyage réutilisées par tous les modèles staging.
    Une macro = un morceau de SQL généré par Jinja : on écrit la règle une fois,
    et dbt la recopie partout où elle est appelée (voir target/compiled/).
#}


{# Texte : supprime les espaces en trop et transforme les "fausses valeurs" en NULL #}
{% macro clean_text(column) -%}
    case
        when upper(trim({{ column }})) in ('', 'N/A', 'NA', 'NULL', 'NONE', '-')
            then null
        else trim(regexp_replace({{ column }}, '\\s+', ' '))
    end
{%- endmacro %}


{# Code (ex : ' tp001 ' -> 'TP001') : majuscules, aucun espace #}
{% macro clean_code(column) -%}
    nullif(upper(regexp_replace({{ clean_text(column) }}, '\\s', '')), '')
{%- endmacro %}


{#
    Date au format français, quel que soit le séparateur.
    Formats rencontrés : 06/01/2016, 2016-01-06, 06-01-2016, 06.01.2016, 06/01/16
    On teste la forme exacte avec une expression régulière avant de convertir :
    ainsi '06/01/16' n'est jamais lu comme l'an 16.
    Une valeur qui ne correspond à aucun format donne NULL (=> rejet).
#}
{% macro parse_date_fr(column) -%}
    case
        when regexp_like(trim({{ column }}), '\\d{2}/\\d{2}/\\d{4}')   then try_to_date(trim({{ column }}), 'DD/MM/YYYY')
        when regexp_like(trim({{ column }}), '\\d{4}-\\d{2}-\\d{2}')   then try_to_date(trim({{ column }}), 'YYYY-MM-DD')
        when regexp_like(trim({{ column }}), '\\d{2}-\\d{2}-\\d{4}')   then try_to_date(trim({{ column }}), 'DD-MM-YYYY')
        when regexp_like(trim({{ column }}), '\\d{2}\\.\\d{2}\\.\\d{4}') then try_to_date(trim({{ column }}), 'DD.MM.YYYY')
        when regexp_like(trim({{ column }}), '\\d{2}/\\d{2}/\\d{2}')   then try_to_date(trim({{ column }}), 'DD/MM/YY')
    end
{%- endmacro %}


{#
    Montant : '444 000,00', '1966.22', '535,01 €' -> 444000.00, 1966.22, 535.01
    On garde uniquement chiffres, virgule, point et signe moins, puis virgule -> point.
#}
{% macro parse_amount(column, precision=18, scale=2) -%}
    try_to_decimal(
        replace(regexp_replace({{ column }}, '[^0-9,.-]', ''), ',', '.'),
        {{ precision }}, {{ scale }}
    )
{%- endmacro %}


{# Taux : '0,73', '0,73 %', '0.73' -> 0.7300 (en pourcentage) #}
{% macro parse_rate(column) -%}
    {{ parse_amount(column, 6, 4) }}
{%- endmacro %}
