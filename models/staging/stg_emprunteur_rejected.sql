-- Emprunteurs écartés de stg_emprunteur, avec le motif du rejet
{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ dbt_utils.generate_surrogate_key(['id_emprunteur', 'lb_nom_emprunteur', 'lb_prenom_emprunteur', 'cd_type_emprunteur', 'cd_statut_emprunteur', 'rn']) }} as rejection_id,
    id_emprunteur,
    lb_nom_emprunteur,
    lb_prenom_emprunteur,
    dt_naissance_emprunteur_brut,
    cd_type_emprunteur,
    cd_statut_emprunteur,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_emprunteur is null        then 'identifiant manquant'
        when lb_nom_emprunteur is null    then 'nom manquant'
        when lb_prenom_emprunteur is null then 'prénom manquant'
        when cd_type_emprunteur is null   then 'type emprunteur manquant'
        when cd_statut_emprunteur is null then 'statut emprunteur manquant'
        when rn > 1                       then 'doublon'
    end as rejected_reason
from {{ ref('_stg_emprunteur_deduplicated') }}
where rn > 1
    or id_emprunteur is null
    or lb_nom_emprunteur is null
    or lb_prenom_emprunteur is null
    or cd_type_emprunteur is null
    or cd_statut_emprunteur is null
