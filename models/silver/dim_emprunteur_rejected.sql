-- Versions d'emprunteur écartées de dim_emprunteur : code inconnu des référentiels
select
    id_emprunteur,
    num_version,
    lb_nom_emprunteur,
    lb_prenom_emprunteur,
    cd_postal_emprunteur,
    cd_type_emprunteur,
    cd_statut_emprunteur,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_dim_type_emprunteur is null   then 'type emprunteur inconnu'
        when id_dim_statut_emprunteur is null then 'statut emprunteur inconnu'
        else 'code postal inconnu'
    end as rejected_reason
from {{ ref('_dim_emprunteur_joined') }}
where id_dim_type_emprunteur is null
    or id_dim_statut_emprunteur is null
    or (cd_postal_emprunteur is not null and id_dim_code_postal is null)
