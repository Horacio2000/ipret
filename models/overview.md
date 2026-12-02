{% docs __overview__ %}

# Projet iPret : entrepôt de données de suivi des prêts

Ce projet dbt transforme les données brutes de suivi des prêts en un modèle en étoile prêt pour l'analyse.

## Architecture médaillon

| Couche | Schéma Snowflake | Contenu |
| --- | --- | --- |
| **Bronze** | `IPRET.BRONZE` | Tables brutes chargées par Talend (tout en VARCHAR), vues `stg_*` de nettoyage, seed des codes postaux |
| **Silver** | `IPRET.SILVER` | Snapshots SCD2, dimensions et faits normalisés, tables de rejets |
| **Gold** | `IPRET.GOLD` | Schéma en étoile dénormalisé : 6 dimensions (`dim_calendar`, `dim_emprunteur`, `dim_type_pret`, `dim_statut_pret`, `dim_periodicite_remboursement`, `dim_mode_remboursement`) et 2 faits (`fact_pret`, `fact_remboursement`) |

## Nettoyage (staging)

Pour chaque table : un modèle `_stg_X_deduplicated` nettoie et numérote les doublons,
`stg_X` garde les lignes valides et `stg_X_rejected` conserve les lignes écartées avec leur motif.

- Valeurs manquantes `''`, `'N/A'`, `'NULL'`, `'-'` remplacées par NULL.
- Dates converties depuis 5 formats (macro `parse_date_fr`).
- Montants `444 000,00`, `535,01 €`, `1966.22` convertis en nombres (macro `parse_amount`).

## Historisation (SCD Type 2)

Les snapshots `snap_emprunteur` et `snap_pret` gardent chaque version d'un emprunteur ou d'un prêt
avec sa période de validité. Les faits de remboursement sont rattachés à la version valable à la date du paiement.

{% enddocs %}
