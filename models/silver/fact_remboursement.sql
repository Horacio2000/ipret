-- Table de faits des remboursements : une ligne par échéance payée.
-- Mesures : montant remboursé = capital payé + intérêts payés, nombre de remboursements.
select
    id_remboursement,
    id_pret,
    id_dim_calendar,
    id_dim_mode_remboursement,
    id_dim_pret,
    id_dim_emprunteur,
    mt_rembourse,
    mt_capital_paye,
    mt_interet_paye,
    1 as nb_remboursement
from {{ ref('_fact_remboursement_joined') }}
where id_dim_calendar is not null
    and id_dim_mode_remboursement is not null
    and id_dim_pret is not null
    and id_dim_emprunteur is not null
