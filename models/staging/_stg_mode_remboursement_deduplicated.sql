-- Nettoyage de la table mode_remboursement + numérotation des doublons
with cleaned as
(
    select
        {{ clean_code('cd_mode_remboursement') }} as cd_mode_remboursement,
        {{ clean_text('lb_mode_remboursement') }} as lb_mode_remboursement
    from {{ source('bronze', 'tb_mode_remboursement') }}
)
select
    *,
    -- rn = 1 : la ligne gardée ; rn > 1 : un doublon du même code
    row_number() over (partition by cd_mode_remboursement order by lb_mode_remboursement) as rn
from cleaned
