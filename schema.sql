-- Einmal im Supabase SQL Editor ausführen (SQL Editor > New query > Run).
create table if not exists public.items (
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  id text not null,
  data jsonb not null,
  u bigint not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);
create index if not exists items_user_updated on public.items (user_id, updated_at);

create or replace function public.items_touch() returns trigger language plpgsql as $$
begin new.updated_at := now(); return new; end $$;
drop trigger if exists items_touch on public.items;
create trigger items_touch before insert or update on public.items
  for each row execute function public.items_touch();

alter table public.items enable row level security;
drop policy if exists "eigene Daten" on public.items;
create policy "eigene Daten" on public.items for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Zugriffsrechte für angemeldete Nutzer (neuere Projekte vergeben sie nicht automatisch)
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.items to authenticated;
notify pgrst, 'reload schema';
