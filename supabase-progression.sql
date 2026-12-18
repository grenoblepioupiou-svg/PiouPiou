-- Piou! Piou! : sauvegarde de la progression + "J'ai déjà un compte" (pseudo + date de naissance)
-- À coller en entier dans Supabase > SQL Editor, puis "Run". Rien d'autre à faire.
-- Le jeu ne peut JAMAIS lire les dates de naissance : il peut seulement demander
-- "ce pseudo et cette date vont-ils ensemble ?" et lire/écrire la progression de ce joueur-là.
do $piou$
begin
  execute $q$create table if not exists public.progression (
  pseudo text not null,
  naissance date not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (pseudo, naissance)
)$q$;
  execute $q$alter table public.progression enable row level security$q$;
  execute $q$revoke all on public.progression from anon, authenticated$q$;

  -- Vérifie pseudo + date de naissance et rend la progression sauvegardée (ou null si ça ne correspond pas)
  execute $q$create or replace function public.retrouver_compte(p_pseudo text, p_naissance date)
returns json language plpgsql security definer set search_path = public as $fn$
declare ps text; d jsonb;
begin
  select i.pseudo into ps from inscriptions i
   where lower(i.pseudo) = lower(trim(p_pseudo)) and i.naissance = p_naissance
   order by i.created_at desc limit 1;
  if ps is null then
    perform pg_sleep(0.6);
    return null;
  end if;
  select p.data into d from progression p where p.pseudo = lower(ps) and p.naissance = p_naissance;
  return json_build_object('pseudo', ps, 'data', coalesce(d, '{}'::jsonb));
end $fn$$q$;

  -- Enregistre la progression d'un joueur inscrit (pseudo + date de naissance doivent correspondre)
  execute $q$create or replace function public.sauver_progression(p_pseudo text, p_naissance date, p_data jsonb)
returns boolean language plpgsql security definer set search_path = public as $fn$
begin
  if p_data is null or pg_column_size(p_data) > 60000 then return false; end if;
  if not exists (select 1 from inscriptions i where lower(i.pseudo) = lower(trim(p_pseudo)) and i.naissance = p_naissance) then
    perform pg_sleep(0.6);
    return false;
  end if;
  insert into progression (pseudo, naissance, data, updated_at)
  values (lower(trim(p_pseudo)), p_naissance, p_data, now())
  on conflict (pseudo, naissance) do update set data = excluded.data, updated_at = now();
  return true;
end $fn$$q$;

  execute $q$revoke all on function public.retrouver_compte(text, date), public.sauver_progression(text, date, jsonb) from public$q$;
  execute $q$grant execute on function public.retrouver_compte(text, date), public.sauver_progression(text, date, jsonb) to anon$q$;
end
$piou$;
