-- Dimension calendrier : un jour par ligne, du 01/01/2015 au 31/12/2030 (5 844 jours).
-- row_number() garantit des jours consécutifs (seq4() seul peut laisser des trous).
with jours as
(
    select dateadd(day, row_number() over (order by seq4()) - 1, '2015-01-01'::date) as dt_calendar
    from table(generator(rowcount => 5844))
)
select
    to_number(to_char(dt_calendar, 'YYYYMMDD')) as id_dim_calendar,
    dt_calendar,
    day(dt_calendar) as nb_jour,
    -- dayofweekiso : 1 = lundi ... 7 = dimanche, quel que soit le paramétrage du compte
    decode(dayofweekiso(dt_calendar),
        1, 'Lundi', 2, 'Mardi', 3, 'Mercredi', 4, 'Jeudi',
        5, 'Vendredi', 6, 'Samedi', 7, 'Dimanche') as lb_jour,
    month(dt_calendar) as nb_mois,
    decode(month(dt_calendar),
        1, 'Janvier', 2, 'Février', 3, 'Mars', 4, 'Avril', 5, 'Mai', 6, 'Juin',
        7, 'Juillet', 8, 'Août', 9, 'Septembre', 10, 'Octobre', 11, 'Novembre', 12, 'Décembre') as lb_mois,
    decode(month(dt_calendar),
        1, 'Janv', 2, 'Fév', 3, 'Mars', 4, 'Avr', 5, 'Mai', 6, 'Juin',
        7, 'Juil', 8, 'Août', 9, 'Sept', 10, 'Oct', 11, 'Nov', 12, 'Déc') as lb_mois_court,
    quarter(dt_calendar) as nb_trimestre,
    'T' || quarter(dt_calendar) as lb_trimestre,
    iff(quarter(dt_calendar) <= 2, 1, 2) as nb_semestre,
    'S' || iff(quarter(dt_calendar) <= 2, 1, 2) as lb_semestre,
    year(dt_calendar) as nb_annee
from jours
