-- Prêts écartés de stg_pret, avec le motif du rejet
-- rn fait partie de la clé : 3 copies identiques d'un prêt donnent 2 rejets distincts.
{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ dbt_utils.generate_surrogate_key(['id_pret', 'dt_pret_brut', 'mt_pret_brut', 'tx_interet_pret_brut', 'id_emprunteur', 'rn']) }} as rejection_id,
    id_pret,
    dt_pret_brut,
    mt_pret_brut,
    nb_duree_remboursement,
    tx_interet_pret_brut,
    cd_type_pret,
    id_emprunteur,
    cd_statut_pret,
    cd_periodicite_remboursement,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_pret is null                      then 'identifiant manquant'
        when dt_pret is null                      then 'date de prêt manquante ou invalide'
        when mt_pret is null                      then 'montant manquant ou invalide'
        when nb_duree_remboursement is null       then 'durée manquante ou invalide'
        when tx_interet_pret is null              then 'taux manquant ou invalide'
        when cd_type_pret is null                 then 'type de prêt manquant'
        when id_emprunteur is null                then 'emprunteur manquant'
        when cd_statut_pret is null               then 'statut de prêt manquant'
        when cd_periodicite_remboursement is null then 'périodicité manquante'
        when rn > 1                               then 'doublon'
    end as rejected_reason
from {{ ref('_stg_pret_deduplicated') }}
where rn > 1
    or id_pret is null
    or dt_pret is null
    or mt_pret is null
    or nb_duree_remboursement is null
    or tx_interet_pret is null
    or cd_type_pret is null
    or id_emprunteur is null
    or cd_statut_pret is null
    or cd_periodicite_remboursement is null
