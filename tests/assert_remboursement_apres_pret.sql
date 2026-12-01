-- Test singulier : un remboursement ne peut pas être antérieur à la date du prêt.
-- Le test réussit si la requête ne renvoie AUCUNE ligne.
select
    r.id_remboursement,
    r.dt_remboursement,
    p.id_pret,
    p.dt_pret
from {{ ref('stg_remboursement') }} r
    inner join {{ ref('stg_pret') }} p
        on r.id_pret = p.id_pret
where r.dt_remboursement < p.dt_pret
