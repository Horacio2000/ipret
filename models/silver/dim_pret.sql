-- Dimension prêt historisée (SCD Type 2) : une ligne par version du contrat.
-- Elle décrit le prêt (type, statut, périodicité) ; les montants sont dans fact_pret.
select
    row_number() over (order by dbt_scd_id) as id_dim_pret,
    valid_from,
    valid_to,
    is_current_version,
    id_pret,
    dt_pret,
    id_dim_type_pret,
    id_dim_statut_pret,
    id_dim_periodicite_remboursement
from {{ ref('_dim_pret_joined') }}
where id_dim_type_pret is not null
    and id_dim_statut_pret is not null
    and id_dim_periodicite_remboursement is not null
