-- Une ligne par code de périodicité de remboursement, sans doublon ni valeur manquante
select cd_periodicite_remboursement, lb_periodicite_remboursement
from {{ ref('_stg_periodicite_remboursement_deduplicated') }}
where rn = 1
    and cd_periodicite_remboursement is not null
    and lb_periodicite_remboursement is not null
