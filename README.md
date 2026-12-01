# iPret : projet dbt

Transformation des données de suivi des prêts : Bronze (Talend) → Silver → Gold, sur Snowflake.

## Prérequis

1. Environnement Python avec `dbt-core` et `dbt-snowflake` (celui de `DEV_DBT\SALE_MANAGEMENT\dbt-env` convient).
2. Un profil `ipret` dans `C:\Users\<toi>\.dbt\profiles.yml` (database `IPRET`, schema `BRONZE`).
3. Les tables Bronze chargées par Talend (`jRunAllBronzeJob_run.bat`).

## Ordre des commandes

```bat
dbt debug                      :: vérifie la connexion à Snowflake
dbt deps                       :: installe dbt_utils
dbt seed                       :: charge le référentiel des codes postaux
dbt run --select staging       :: crée les vues de nettoyage (lues par les snapshots)
dbt snapshot                   :: historisation SCD2 des emprunteurs et des prêts
dbt run                        :: construit Silver et Gold
dbt test                       :: tests de données + tests unitaires
dbt docs generate
dbt docs serve                 :: ouvre la documentation et le lineage graph
```

`dbt build` enchaîne seed, run, snapshot et test dans l'ordre du graphe, en une seule commande.

## Démontrer le SCD2

```sql
-- 1. Changer le statut d'un emprunteur dans la zone Bronze
update ipret.bronze.tb_emprunteur set cd_statut_emprunteur = 'SE003' where id_emprunteur = '1';
```

```bat
:: 2. Relancer le snapshot puis le pipeline
dbt snapshot
dbt run
```

```sql
-- 3. Voir les deux versions de l'emprunteur
select id_emprunteur, cd_statut_emprunteur, dbt_valid_from, dbt_valid_to
from ipret.silver.snap_emprunteur
where id_emprunteur = '1'
order by dbt_valid_from;
```
