-- Nettoyage de la table statut_emprunteur + numérotation des doublons
with cleaned as
(
    select
        {{ clean_code('cd_statut_emprunteur') }} as cd_statut_emprunteur,
        {{ clean_text('lb_statut_emprunteur') }} as lb_statut_emprunteur
    from {{ source('bronze', 'tb_statut_emprunteur') }}
)
select
    *,
    -- rn = 1 : la ligne gardée ; rn > 1 : un doublon du même code
    row_number() over (partition by cd_statut_emprunteur order by lb_statut_emprunteur) as rn
from cleaned
