-- Nettoyage des emprunteurs + numérotation des doublons
-- Valeurs manquantes : '', 'N/A', 'NULL', '-' deviennent NULL (macro clean_text).
-- Pas d'initcap sur les noms : "Guyomarc'h" deviendrait "Guyomarc'H".
with cleaned as
(
    select
        {{ clean_code('id_emprunteur') }} as id_emprunteur,

        -- Civilité : seules 'M.' et 'Mme' sont valides
        case
            when {{ clean_text('lb_civilite_emprunteur') }} in ('M.', 'Mme')
                then {{ clean_text('lb_civilite_emprunteur') }}
        end as lb_civilite_emprunteur,

        {{ clean_text('lb_nom_emprunteur') }}    as lb_nom_emprunteur,
        {{ clean_text('lb_prenom_emprunteur') }} as lb_prenom_emprunteur,

        {{ parse_date_fr('dt_naissance_emprunteur') }} as dt_naissance_emprunteur,
        dt_naissance_emprunteur                        as dt_naissance_emprunteur_brut,

        -- E-mail : en minuscules, NULL s'il n'a pas la forme x@y.z
        case
            when regexp_like(lower({{ clean_text('lb_email_emprunteur') }}), '[a-z0-9._%+-]+@[a-z0-9.-]+\\.[a-z]{2,}')
                then lower({{ clean_text('lb_email_emprunteur') }})
        end as lb_email_emprunteur,

        -- Code postal : exactement 5 chiffres, sinon NULL
        case
            when regexp_like({{ clean_text('cd_postal_emprunteur') }}, '\\d{5}')
                then {{ clean_text('cd_postal_emprunteur') }}
        end as cd_postal_emprunteur,

        {{ clean_code('cd_type_emprunteur') }}   as cd_type_emprunteur,
        {{ clean_code('cd_statut_emprunteur') }} as cd_statut_emprunteur

    from {{ source('bronze', 'tb_emprunteur') }}
)
select
    *,
    row_number() over (partition by id_emprunteur order by lb_nom_emprunteur, lb_prenom_emprunteur) as rn
from cleaned
