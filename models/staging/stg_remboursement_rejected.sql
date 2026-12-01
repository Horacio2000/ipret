-- Remboursements écartés de stg_remboursement, avec le motif du rejet
{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ dbt_utils.generate_surrogate_key(['id_remboursement', 'dt_remboursement_brut', 'mt_rembourse_brut', 'id_pret', 'rn']) }} as rejection_id,
    id_remboursement,
    dt_remboursement_brut,
    mt_rembourse_brut,
    cd_mode_remboursement,
    id_pret,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_remboursement is null      then 'identifiant manquant'
        when dt_remboursement is null      then 'date manquante ou invalide'
        when mt_rembourse is null          then 'montant remboursé manquant ou invalide'
        when mt_capital_paye is null       then 'capital payé manquant ou invalide'
        when mt_interet_paye is null       then 'intérêts payés manquants ou invalides'
        when cd_mode_remboursement is null then 'mode de remboursement manquant'
        when id_pret is null               then 'prêt manquant'
        when rn > 1                        then 'doublon'
    end as rejected_reason
from {{ ref('_stg_remboursement_deduplicated') }}
where rn > 1
    or id_remboursement is null
    or dt_remboursement is null
    or mt_rembourse is null
    or mt_capital_paye is null
    or mt_interet_paye is null
    or cd_mode_remboursement is null
    or id_pret is null
