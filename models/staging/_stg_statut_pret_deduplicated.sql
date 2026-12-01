-- Nettoyage de la table statut_pret + numérotation des doublons
with cleaned as
(
    select
        {{ clean_code('cd_statut_pret') }} as cd_statut_pret,
        {{ clean_text('lb_statut_pret') }} as lb_statut_pret
    from {{ source('bronze', 'tb_statut_pret') }}
)
select
    *,
    -- rn = 1 : la ligne gardée ; rn > 1 : un doublon du même code
    row_number() over (partition by cd_statut_pret order by lb_statut_pret) as rn
from cleaned
