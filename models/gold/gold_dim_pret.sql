{{ config(alias='dim_pret') }}
-- Dimension prêt dénormalisée (SCD2) : type, statut et périodicité en clair
select
    p.id_dim_pret,
    p.valid_from,
    p.valid_to,
    p.is_current_version,
    p.id_pret,
    p.dt_pret,
    tp.cd_type_pret,
    tp.lb_type_pret,
    sp.cd_statut_pret,
    sp.lb_statut_pret,
    pr.cd_periodicite_remboursement,
    pr.lb_periodicite_remboursement
from {{ ref('dim_pret') }} p
    inner join {{ ref('dim_type_pret') }} tp on p.id_dim_type_pret = tp.id_dim_type_pret
    inner join {{ ref('dim_statut_pret') }} sp on p.id_dim_statut_pret = sp.id_dim_statut_pret
    inner join {{ ref('dim_periodicite_remboursement') }} pr
        on p.id_dim_periodicite_remboursement = pr.id_dim_periodicite_remboursement
