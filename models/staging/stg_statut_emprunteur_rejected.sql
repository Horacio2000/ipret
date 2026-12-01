-- Lignes écartées de stg_statut_emprunteur, avec le motif du rejet
{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ dbt_utils.generate_surrogate_key(['cd_statut_emprunteur', 'lb_statut_emprunteur', 'rn']) }} as rejection_id,
    cd_statut_emprunteur,
    lb_statut_emprunteur,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when cd_statut_emprunteur is null then 'code manquant'
        when lb_statut_emprunteur is null then 'libellé manquant'
        when rn > 1       then 'doublon'
    end as rejected_reason
from {{ ref('_stg_statut_emprunteur_deduplicated') }}
where rn > 1
    or cd_statut_emprunteur is null
    or lb_statut_emprunteur is null
