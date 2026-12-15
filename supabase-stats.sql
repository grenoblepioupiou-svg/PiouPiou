-- Piou! Piou! : statistiques anonymes des parties (pour régler le prix des skins)
-- À coller dans Supabase > SQL Editor > New query, puis cliquer sur Run. Une seule fois.

create table if not exists public.parties (
  id bigint generated always as identity primary key,
  joueur text not null check (char_length(joueur) between 8 and 40), -- identifiant aléatoire du téléphone, anonyme
  metres integer not null check (metres between 0 and 100000),
  pepites integer not null check (pepites between 0 and 5000),         -- P! gagnés depuis la chute précédente
  suite boolean not null default false,                                -- true = chute après un « Continuer »
  created_at timestamptz not null default now()
);

-- Le jeu peut seulement AJOUTER une ligne. Personne ne peut lire la table depuis le jeu.
alter table public.parties enable row level security;
drop policy if exists "envoyer une partie" on public.parties;
create policy "envoyer une partie" on public.parties for insert to anon with check (true);
grant insert on public.parties to anon;
