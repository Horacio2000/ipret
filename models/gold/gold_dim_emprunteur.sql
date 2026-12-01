{{ config(alias='dim_emprunteur') }}
-- Dimension emprunteur dénormalisée : libellés et géographie à plat, prêts pour la BI.
-- Valeur manquante -> 'Non renseigné', pour qu'elle apparaisse comme une catégorie dans les rapports.
with geographie as
(
    select
        cp.id_dim_code_postal,
        cp.cd_postal,
        cp.lb_commune_postal,
        d.cd_departement,
        d.lb_departement,
        r.cd_region,
        r.lb_region,
        p.lb_pays
    from {{ ref('dim_code_postal') }} cp
        inner join {{ ref('dim_departement') }} d on cp.id_dim_departement = d.id_dim_departement
        inner join {{ ref('dim_region') }} r on d.id_dim_region = r.id_dim_region
        inner join {{ ref('dim_pays') }} p on r.id_dim_pays = p.id_dim_pays
)
select
    e.id_dim_emprunteur,
    e.valid_from,
    e.valid_to,
    e.is_current_version,
    e.id_emprunteur,
    coalesce(e.lb_civilite_emprunteur, 'Non renseigné') as lb_civilite_emprunteur,
    e.lb_nom_emprunteur,
    e.lb_prenom_emprunteur,
    e.dt_naissance_emprunteur,
    -- âge en années révolues (datediff(year, ...) compterait seulement les changements d'année)
    floor(months_between(current_date(), e.dt_naissance_emprunteur) / 12) as nb_age,
    -- Tranche d'âge calculée ici (et non dans Power BI) : la règle métier vit dans l'entrepôt,
    -- tous les outils de restitution obtiennent les mêmes tranches.
    case
        when e.dt_naissance_emprunteur is null then 'Non renseigné'
        when floor(months_between(current_date(), e.dt_naissance_emprunteur) / 12) < 25 then '18-24 ans'
        when floor(months_between(current_date(), e.dt_naissance_emprunteur) / 12) < 35 then '25-34 ans'
        when floor(months_between(current_date(), e.dt_naissance_emprunteur) / 12) < 45 then '35-44 ans'
        when floor(months_between(current_date(), e.dt_naissance_emprunteur) / 12) < 55 then '45-54 ans'
        when floor(months_between(current_date(), e.dt_naissance_emprunteur) / 12) < 65 then '55-64 ans'
        else '65 ans et plus'
    end as lb_tranche_age,
    -- Ordre d'affichage de la tranche (utilisé par "Trier par colonne" dans Power BI)
    case
        when e.dt_naissance_emprunteur is null then 99
        else least(greatest(floor((floor(months_between(current_date(), e.dt_naissance_emprunteur) / 12) - 15) / 10) + 1, 1), 6)
    end as nb_ordre_tranche_age,
    coalesce(e.lb_email_emprunteur, 'Non renseigné') as lb_email_emprunteur,
    te.cd_type_emprunteur,
    te.lb_type_emprunteur,
    se.cd_statut_emprunteur,
    se.lb_statut_emprunteur,
    coalesce(g.cd_postal, 'Non renseigné')         as cd_postal,
    coalesce(g.lb_commune_postal, 'Non renseigné') as lb_commune,
    coalesce(g.cd_departement, 'Non renseigné')    as cd_departement,
    coalesce(g.lb_departement, 'Non renseigné')    as lb_departement,
    coalesce(g.cd_region, 'Non renseigné')         as cd_region,
    coalesce(g.lb_region, 'Non renseigné')         as lb_region,
    coalesce(g.lb_pays, 'Non renseigné')           as lb_pays
from {{ ref('dim_emprunteur') }} e
    inner join {{ ref('dim_type_emprunteur') }} te on e.id_dim_type_emprunteur = te.id_dim_type_emprunteur
    inner join {{ ref('dim_statut_emprunteur') }} se on e.id_dim_statut_emprunteur = se.id_dim_statut_emprunteur
    left join geographie g on e.id_dim_code_postal = g.id_dim_code_postal
