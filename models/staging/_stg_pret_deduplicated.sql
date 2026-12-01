-- Nettoyage des prêts + numérotation des doublons
-- On garde aussi la valeur brute des colonnes converties (_brut) :
-- si la conversion échoue, la table de rejets montre ce qui était dans le fichier.
with cleaned as
(
    select
        {{ clean_code('id_pret') }} as id_pret,

        {{ parse_date_fr('dt_pret') }} as dt_pret,
        dt_pret                        as dt_pret_brut,

        {{ parse_amount('mt_pret') }} as mt_pret,
        mt_pret                       as mt_pret_brut,

        try_to_number({{ clean_text('nb_duree_remboursement') }}) as nb_duree_remboursement,

        {{ parse_rate('tx_interet_pret') }} as tx_interet_pret,
        tx_interet_pret                     as tx_interet_pret_brut,

        {{ clean_code('cd_type_pret') }}                 as cd_type_pret,
        {{ clean_code('id_emprunteur') }}                as id_emprunteur,
        {{ clean_code('cd_statut_pret') }}               as cd_statut_pret,
        {{ clean_code('cd_periodicite_remboursement') }} as cd_periodicite_remboursement

    from {{ source('bronze', 'tb_pret') }}
)
select
    *,
    row_number() over (partition by id_pret order by dt_pret, mt_pret) as rn
from cleaned
