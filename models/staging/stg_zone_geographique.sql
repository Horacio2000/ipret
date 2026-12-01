-- Une ligne par couple (commune INSEE, code postal), toutes les colonnes renseignées
select
    cd_commune_insee,
    lb_commune_postal,
    cd_postal,
    lb_commune,
    cd_departement,
    lb_departement,
    cd_region,
    lb_region
from {{ ref('_stg_zone_geographique_deduplicated') }}
where rn = 1
    and cd_commune_insee is not null
    and cd_postal is not null
    and lb_commune is not null
    and cd_departement is not null
    and lb_departement is not null
    and cd_region is not null
    and lb_region is not null
