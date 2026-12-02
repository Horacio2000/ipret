{{ config(alias='dim_type_pret') }}
-- Dimension type de prêt (immobilier, automobile, étudiant)
select
    id_dim_type_pret,
    cd_type_pret,
    lb_type_pret
from {{ ref('dim_type_pret') }}
