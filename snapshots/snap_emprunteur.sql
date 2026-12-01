{#
    Historisation SCD Type 2 des emprunteurs.

    À chaque "dbt snapshot", dbt compare stg_emprunteur avec la table silver.snap_emprunteur :
      - nouvel emprunteur          -> une ligne insérée (dbt_valid_to = NULL : version courante)
      - une colonne de check_cols a changé (ex : statut Actif -> Suspendu)
                                   -> l'ancienne version est fermée (dbt_valid_to = date du changement)
                                      et une nouvelle version est insérée
      - rien n'a changé            -> rien ne bouge
    On garde donc tout l'historique des changements de statut, type, adresse, e-mail...
#}
{% snapshot snap_emprunteur %}
    {{
        config(
            target_schema='silver',
            unique_key='id_emprunteur',
            strategy='check',
            check_cols=[
                'lb_civilite_emprunteur',
                'lb_nom_emprunteur',
                'lb_prenom_emprunteur',
                'lb_email_emprunteur',
                'cd_postal_emprunteur',
                'cd_type_emprunteur',
                'cd_statut_emprunteur'
            ]
        )
    }}
select
    id_emprunteur,
    lb_civilite_emprunteur,
    lb_nom_emprunteur,
    lb_prenom_emprunteur,
    dt_naissance_emprunteur,
    lb_email_emprunteur,
    cd_postal_emprunteur,
    cd_type_emprunteur,
    cd_statut_emprunteur
from {{ ref('stg_emprunteur') }}

{% endsnapshot %}
