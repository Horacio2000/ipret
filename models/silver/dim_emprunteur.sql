-- Dimension emprunteur historisée (SCD Type 2) : une ligne par version d'emprunteur.
-- Un emprunteur sans code postal est gardé (id_dim_code_postal NULL = "non renseigné") ;
-- un code postal renseigné mais inconnu du référentiel est rejeté.
select
    row_number() over (order by dbt_scd_id) as id_dim_emprunteur,
    valid_from,
    valid_to,
    is_current_version,
    id_emprunteur,
    lb_civilite_emprunteur,
    lb_nom_emprunteur,
    lb_prenom_emprunteur,
    dt_naissance_emprunteur,
    lb_email_emprunteur,
    id_dim_code_postal,
    id_dim_type_emprunteur,
    id_dim_statut_emprunteur
from {{ ref('_dim_emprunteur_joined') }}
where id_dim_type_emprunteur is not null
    and id_dim_statut_emprunteur is not null
    and (cd_postal_emprunteur is null or id_dim_code_postal is not null)
