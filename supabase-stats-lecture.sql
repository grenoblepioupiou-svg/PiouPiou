-- Piou! Piou! : lire les statistiques (Supabase > SQL Editor > New query > Run)

-- 1) Par jour : combien de joueurs, et ce que gagne un joueur « moyen » (la médiane)
with j as (
  select joueur, (created_at at time zone 'Europe/Paris')::date as jour,
         sum(pepites) as p, count(*) filter (where not suite) as parties, max(metres) as record
  from public.parties group by 1, 2
)
select jour,
       count(*) as joueurs,
       percentile_cont(0.5) within group (order by p)       as "P! par joueur (médiane)",
       percentile_cont(0.5) within group (order by parties) as "parties par joueur (médiane)",
       round(avg(p))                                        as "P! par joueur (moyenne)"
from j group by jour order by jour desc;

-- 2) Par partie : P! et mètres d'une partie typique
select count(*) as parties,
       percentile_cont(0.5) within group (order by pepites) as "P! par partie (médiane)",
       percentile_cont(0.5) within group (order by metres)  as "mètres par partie (médiane)"
from public.parties where not suite;
