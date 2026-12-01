-- Prêts écartés de fact_pret : une dimension n'a pas été trouvée
select
    id_pret,
    dt_pret,
    id_emprunteur,
    mt_pret,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_dim_calendar is null   then 'date hors calendrier'
        when id_dim_emprunteur is null then 'emprunteur inconnu ou rejeté'
        else 'prêt absent de dim_pret'
    end as rejected_reason
from {{ ref('_fact_pret_joined') }}
where id_dim_calendar is null
    or id_dim_emprunteur is null
    or id_dim_pret is null
