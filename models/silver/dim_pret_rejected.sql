-- Versions de prêt écartées de dim_pret : code inconnu des référentiels
select
    id_pret,
    num_version,
    cd_type_pret,
    cd_statut_pret,
    cd_periodicite_remboursement,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_dim_type_pret is null   then 'type de prêt inconnu'
        when id_dim_statut_pret is null then 'statut de prêt inconnu'
        else 'périodicité inconnue'
    end as rejected_reason
from {{ ref('_dim_pret_joined') }}
where id_dim_type_pret is null
    or id_dim_statut_pret is null
    or id_dim_periodicite_remboursement is null
