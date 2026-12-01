-- Nettoyage de la table type_pret + numérotation des doublons
with cleaned as
(
    select
        {{ clean_code('cd_type_pret') }} as cd_type_pret,
        {{ clean_text('lb_type_pret') }} as lb_type_pret
    from {{ source('bronze', 'tb_type_pret') }}
)
select
    *,
    -- rn = 1 : la ligne gardée ; rn > 1 : un doublon du même code
    row_number() over (partition by cd_type_pret order by lb_type_pret) as rn
from cleaned
