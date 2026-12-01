-- Dimension statut_pret : une clé technique (id_dim_...) par code
select
    row_number() over (order by cd_statut_pret) as id_dim_statut_pret,
    cd_statut_pret,
    lb_statut_pret
from {{ ref('stg_statut_pret') }}
