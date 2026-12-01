-- Étape intermédiaire : chaque prêt rattaché à ses dimensions.
-- fact_pret décrit le portefeuille ACTUEL : on prend la version courante
-- du prêt (statut actuel) et de l'emprunteur.
{{ config(materialized='view') }}

select
    p.id_pret,
    p.dt_pret,
    p.id_emprunteur,
    ca.id_dim_calendar,
    e.id_dim_emprunteur,
    dp.id_dim_pret,
    p.mt_pret,
    p.nb_duree_remboursement,
    p.tx_interet_pret
from {{ ref('stg_pret') }} p
    left join {{ ref('dim_calendar') }} ca
        on p.dt_pret = ca.dt_calendar
    left join {{ ref('dim_emprunteur') }} e
        on p.id_emprunteur = e.id_emprunteur
        and e.is_current_version = 1
    left join {{ ref('dim_pret') }} dp
        on p.id_pret = dp.id_pret
        and dp.is_current_version = 1
