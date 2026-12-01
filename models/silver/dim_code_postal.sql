-- Dimension code postal : une ligne par code postal.
-- Un code postal peut couvrir plusieurs communes (ex : 01400 -> 9 communes) :
-- on garde le nom d'acheminement de la première commune et le nombre de communes.
-- Le grain est le code postal, car c'est la seule information géographique de l'emprunteur.
with communes as
(
    select
        cd_postal,
        lb_commune_postal,
        cd_departement,
        count(*) over (partition by cd_postal) as nb_communes,
        row_number() over (partition by cd_postal order by cd_commune_insee) as rn
    from {{ ref('stg_zone_geographique') }}
)
select
    row_number() over (order by c.cd_postal) as id_dim_code_postal,
    c.cd_postal,
    c.lb_commune_postal,
    c.nb_communes,
    d.id_dim_departement
from communes c
    inner join {{ ref('dim_departement') }} d
        on c.cd_departement = d.cd_departement
where c.rn = 1
