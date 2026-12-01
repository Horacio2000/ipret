{{ config(alias='dim_calendar') }}
-- Calendrier limité à la période couverte par les deux tables de faits
with bornes as
(
    select min(id_dim_calendar) as min_dt, max(id_dim_calendar) as max_dt
    from (
        select id_dim_calendar from {{ ref('fact_pret') }}
        union all
        select id_dim_calendar from {{ ref('fact_remboursement') }}
    )
)
select
    c.id_dim_calendar,
    c.dt_calendar,
    c.nb_jour,
    c.lb_jour,
    c.nb_mois,
    c.lb_mois,
    c.lb_mois_court,
    c.nb_trimestre,
    c.lb_trimestre,
    c.nb_semestre,
    c.lb_semestre,
    c.nb_annee
from {{ ref('dim_calendar') }} c
    inner join bornes b
        on c.id_dim_calendar between b.min_dt and b.max_dt
