-- Table de faits des prêts : une ligne par prêt.
-- Mesures : montant emprunté, durée (en mois), taux d'intérêt, nombre de prêts.
select
    id_pret,
    id_dim_calendar,
    id_dim_emprunteur,
    id_dim_pret,
    mt_pret,
    nb_duree_remboursement,
    tx_interet_pret,
    1 as nb_pret
from {{ ref('_fact_pret_joined') }}
where id_dim_calendar is not null
    and id_dim_emprunteur is not null
    and id_dim_pret is not null
