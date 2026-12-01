-- Nettoyage de la table periodicite_remboursement + numérotation des doublons
with cleaned as
(
    select
        {{ clean_code('cd_periodicite_remboursement') }} as cd_periodicite_remboursement,
        {{ clean_text('lb_periodicite_remboursement') }} as lb_periodicite_remboursement
    from {{ source('bronze', 'tb_periodicite_remboursement') }}
)
select
    *,
    -- rn = 1 : la ligne gardée ; rn > 1 : un doublon du même code
    row_number() over (partition by cd_periodicite_remboursement order by lb_periodicite_remboursement) as rn
from cleaned
