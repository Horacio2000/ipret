-- Dimension département, rattachée à sa région
with departements as
(
    select distinct cd_departement, lb_departement, cd_region
    from {{ ref('stg_zone_geographique') }}
),
deduplicated as
(
    select
        cd_departement,
        lb_departement,
        cd_region,
        row_number() over (partition by cd_departement order by lb_departement) as rn
    from departements
)
select
    row_number() over (order by d.cd_departement) as id_dim_departement,
    d.cd_departement,
    d.lb_departement,
    r.id_dim_region
from deduplicated d
    inner join {{ ref('dim_region') }} r
        on d.cd_region = r.cd_region
where d.rn = 1
