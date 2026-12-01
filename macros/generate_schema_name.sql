{#
    Par défaut, dbt nomme le schéma "<schéma du profil>_<schéma custom>" (ex : BRONZE_silver).
    Cette surcharge utilise le schéma custom tel quel : silver, gold.
    Sans schéma custom, le modèle va dans le schéma du profil (BRONZE).
#}
{% macro generate_schema_name(custom_schema_name, node) -%}

    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}

{%- endmacro %}
