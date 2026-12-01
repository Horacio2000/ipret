-- Nettoyage du seed des codes postaux (base La Poste)
-- Attention : code_commune_postal est le code INSEE de la commune,
-- code_postal est le code postal (un code postal peut couvrir plusieurs communes).
with cleaned as
(
    select
        nullif(lpad(trim(code_commune_postal), 5, '0'), '') as cd_commune_insee,
        {{ clean_text('nom_commune_postal') }}              as lb_commune_postal,
        nullif(lpad(trim(code_postal), 5, '0'), '')          as cd_postal,
        {{ clean_text('nom_commune_complet') }}             as lb_commune,
        case
            when nullif(trim(code_departement), '') is null then null
            when length(trim(code_departement)) = 1 then lpad(trim(code_departement), 2, '0')
            else trim(code_departement)
        end as cd_departement,
        {{ clean_text('nom_departement') }} as lb_departement,
        case
            when nullif(trim(code_region), '') is null then null
            when length(trim(code_region)) = 1 then lpad(trim(code_region), 2, '0')
            else trim(code_region)
        end as cd_region,
        {{ clean_text('nom_region') }} as lb_region
    from {{ ref('file_zone_geographique') }}
)
select
    *,
    row_number() over (partition by cd_commune_insee, cd_postal order by lb_commune) as rn
from cleaned
