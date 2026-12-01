-- Étape intermédiaire : chaque version du snapshot des prêts rattachée à ses dimensions.
{{ config(materialized='view') }}

with versions as
(
    select
        *,
        row_number() over (partition by id_pret order by dbt_valid_from) as num_version
    from {{ ref('snap_pret') }}
)
select
    v.dbt_scd_id,
    case when v.num_version = 1 then '1900-01-01'::timestamp_ntz else v.dbt_valid_from end as valid_from,
    v.dbt_valid_to as valid_to,
    iff(v.dbt_valid_to is null, 1, 0) as is_current_version,
    v.num_version,
    v.id_pret,
    v.dt_pret,
    v.cd_type_pret,
    v.cd_statut_pret,
    v.cd_periodicite_remboursement,
    tp.id_dim_type_pret,
    sp.id_dim_statut_pret,
    pr.id_dim_periodicite_remboursement
from versions v
    left join {{ ref('dim_type_pret') }} tp
        on v.cd_type_pret = tp.cd_type_pret
    left join {{ ref('dim_statut_pret') }} sp
        on v.cd_statut_pret = sp.cd_statut_pret
    left join {{ ref('dim_periodicite_remboursement') }} pr
        on v.cd_periodicite_remboursement = pr.cd_periodicite_remboursement
