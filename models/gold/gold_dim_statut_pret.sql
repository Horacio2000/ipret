{{ config(alias='dim_statut_pret') }}
-- Dimension statut du prêt (en cours, remboursé, impayé...)
--   fact_pret          : statut actuel du prêt
--   fact_remboursement : statut du prêt à la date du paiement (historique SCD2)
select
    id_dim_statut_pret,
    cd_statut_pret,
    lb_statut_pret
from {{ ref('dim_statut_pret') }}
