{{ config(alias='fact_remboursement') }}
-- Un paiement par ligne. silver.fact_remboursement pointe sur la version du prêt
-- valable À LA DATE DU PAIEMENT (SCD2) : le statut est donc celui de ce jour-là.
select
    f.id_remboursement,
    f.id_pret,
    f.id_dim_calendar,
    f.id_dim_mode_remboursement,
    f.id_dim_emprunteur,
    p.id_dim_type_pret,
    p.id_dim_statut_pret,
    p.id_dim_periodicite_remboursement,
    f.mt_rembourse,
    f.mt_capital_paye,
    f.mt_interet_paye,
    f.nb_remboursement
from {{ ref('fact_remboursement') }} f
    inner join {{ ref('dim_pret') }} p
        on f.id_dim_pret = p.id_dim_pret
