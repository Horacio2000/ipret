-- Remboursements écartés de fact_remboursement : une dimension n'a pas été trouvée
select
    id_remboursement,
    dt_remboursement,
    id_pret,
    id_emprunteur,
    mt_rembourse,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_dim_calendar is null           then 'date hors calendrier'
        when id_dim_mode_remboursement is null then 'mode de remboursement inconnu'
        when id_dim_pret is null               then 'prêt inconnu ou rejeté'
        else 'emprunteur inconnu ou rejeté'
    end as rejected_reason
from {{ ref('_fact_remboursement_joined') }}
where id_dim_calendar is null
    or id_dim_mode_remboursement is null
    or id_dim_pret is null
    or id_dim_emprunteur is null
