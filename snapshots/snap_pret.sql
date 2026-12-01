{#
    Historisation SCD Type 2 des prêts (le "contrat").
    Le statut d'un prêt évolue dans le temps : En cours -> Soldé, ou En cours -> Impayé.
    Le snapshot garde chaque statut successif avec sa période de validité.
    Les montants ne sont pas suivis ici : ils vont dans la table de faits fact_pret.
#}
{% snapshot snap_pret %}
    {{
        config(
            target_schema='silver',
            unique_key='id_pret',
            strategy='check',
            check_cols=['cd_statut_pret', 'cd_type_pret', 'cd_periodicite_remboursement']
        )
    }}
select
    id_pret,
    dt_pret,
    id_emprunteur,
    cd_type_pret,
    cd_statut_pret,
    cd_periodicite_remboursement
from {{ ref('stg_pret') }}

{% endsnapshot %}
