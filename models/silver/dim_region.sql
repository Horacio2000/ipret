-- Dimension région, construite à partir du seed des codes postaux
with regions as
(
    select distinct cd_region, lb_region
    from {{ ref('stg_zone_geographique') }}
),
deduplicated as
(
    select
        cd_region,
        lb_region,
        row_number() over (partition by cd_region order by lb_region) as rn
    from regions
)
select
    row_number() over (order by cd_region) as id_dim_region,
    cd_region,
    lb_region,
    1 as id_dim_pays
from deduplicated
where rn = 1
