-- Nettoyage des remboursements + numérotation des doublons
with cleaned as
(
    select
        {{ clean_code('id_remboursement') }} as id_remboursement,

        {{ parse_date_fr('dt_remboursement') }} as dt_remboursement,
        dt_remboursement                        as dt_remboursement_brut,

        {{ parse_amount('mt_rembourse') }}    as mt_rembourse,
        {{ parse_amount('mt_capital_paye') }} as mt_capital_paye,
        {{ parse_amount('mt_interet_paye') }} as mt_interet_paye,
        mt_rembourse                          as mt_rembourse_brut,

        {{ clean_code('cd_mode_remboursement') }} as cd_mode_remboursement,
        {{ clean_code('id_pret') }}               as id_pret

    from {{ source('bronze', 'tb_remboursement') }}
)
select
    *,
    row_number() over (partition by id_remboursement order by dt_remboursement) as rn
from cleaned
