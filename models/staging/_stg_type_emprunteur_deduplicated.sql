-- Nettoyage de la table type_emprunteur + numérotation des doublons
with cleaned as
(
    select
        {{ clean_code('cd_type_emprunteur') }} as cd_type_emprunteur,
        {{ clean_text('lb_type_emprunteur') }} as lb_type_emprunteur
    from {{ source('bronze', 'tb_type_emprunteur') }}
)
select
    *,
    -- rn = 1 : la ligne gardée ; rn > 1 : un doublon du même code
    row_number() over (partition by cd_type_emprunteur order by lb_type_emprunteur) as rn
from cleaned
