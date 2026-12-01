-- Étape intermédiaire : chaque remboursement rattaché à ses dimensions.
-- Un remboursement est un événement daté : on prend la version du prêt et de
-- l'emprunteur qui était valable à la date du remboursement (jointure SCD2).
{{ config(materialized='view') }}

select
    r.id_remboursement,
    r.dt_remboursement,
    r.id_pret,
    p.id_emprunteur,
    ca.id_dim_calendar,
    mr.id_dim_mode_remboursement,
    dp.id_dim_pret,
    e.id_dim_emprunteur,
    r.mt_rembourse,
    r.mt_capital_paye,
    r.mt_interet_paye
from {{ ref('stg_remboursement') }} r
    left join {{ ref('stg_pret') }} p
        on r.id_pret = p.id_pret
    left join {{ ref('dim_calendar') }} ca
        on r.dt_remboursement = ca.dt_calendar
    left join {{ ref('dim_mode_remboursement') }} mr
        on r.cd_mode_remboursement = mr.cd_mode_remboursement
    left join {{ ref('dim_pret') }} dp
        on r.id_pret = dp.id_pret
        and r.dt_remboursement >= dp.valid_from
        and (r.dt_remboursement < dp.valid_to or dp.valid_to is null)
    left join {{ ref('dim_emprunteur') }} e
        on p.id_emprunteur = e.id_emprunteur
        and r.dt_remboursement >= e.valid_from
        and (r.dt_remboursement < e.valid_to or e.valid_to is null)
