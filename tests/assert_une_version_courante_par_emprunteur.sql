-- Test singulier (SCD2) : chaque emprunteur doit avoir exactement UNE version courante.
-- Renvoie les emprunteurs qui en ont zéro ou plusieurs.
select
    id_emprunteur,
    sum(is_current_version) as nb_versions_courantes
from {{ ref('dim_emprunteur') }}
group by id_emprunteur
having sum(is_current_version) <> 1
