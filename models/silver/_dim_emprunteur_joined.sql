-- Étape intermédiaire : chaque version du snapshot rattachée à ses dimensions.
-- dim_emprunteur garde les lignes complètes, dim_emprunteur_rejected les orphelins.
{{ config(materialized='view') }}

with versions as
(
    select
        *,
        row_number() over (partition by id_emprunteur order by dbt_valid_from) as num_version
    from {{ ref('snap_emprunteur') }}
)
select
    v.dbt_scd_id,
    -- La 1re version est valable "depuis toujours" : sinon un prêt de 2016 ne trouverait
    -- aucune version, puisque le premier snapshot date du jour où on l'a lancé.
    case when v.num_version = 1 then '1900-01-01'::timestamp_ntz else v.dbt_valid_from end as valid_from,
    v.dbt_valid_to as valid_to,
    iff(v.dbt_valid_to is null, 1, 0) as is_current_version,
    v.num_version,
    v.id_emprunteur,
    v.lb_civilite_emprunteur,
    v.lb_nom_emprunteur,
    v.lb_prenom_emprunteur,
    v.dt_naissance_emprunteur,
    v.lb_email_emprunteur,
    v.cd_postal_emprunteur,
    v.cd_type_emprunteur,
    v.cd_statut_emprunteur,
    cp.id_dim_code_postal,
    te.id_dim_type_emprunteur,
    se.id_dim_statut_emprunteur
from versions v
    left join {{ ref('dim_code_postal') }} cp
        on v.cd_postal_emprunteur = cp.cd_postal
    left join {{ ref('dim_type_emprunteur') }} te
        on v.cd_type_emprunteur = te.cd_type_emprunteur
    left join {{ ref('dim_statut_emprunteur') }} se
        on v.cd_statut_emprunteur = se.cd_statut_emprunteur
