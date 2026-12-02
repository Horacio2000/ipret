{{ config(alias='fact_pret') }}
-- Un prêt par ligne. Le prêt n'a plus de dimension propre en GOLD :
-- ses caractéristiques (type, statut, périodicité) sont des dimensions à part.
-- On prend la version COURANTE du prêt (silver.fact_pret pointe déjà dessus).
select
    f.id_pret,
    f.id_dim_calendar,
    f.id_dim_emprunteur,
    p.id_dim_type_pret,
    p.id_dim_statut_pret,
    p.id_dim_periodicite_remboursement,
    f.mt_pret,
    f.nb_duree_remboursement,
    f.tx_interet_pret,
    f.nb_pret
from {{ ref('fact_pret') }} f
    inner join {{ ref('dim_pret') }} p
        on f.id_dim_pret = p.id_dim_pret
