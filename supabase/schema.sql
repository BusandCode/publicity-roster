-- Media team roster: run this once in Supabase → SQL Editor → New query → Run.
-- Anyone can read the roster. Only the admin email below can change it.

-- 1. Who may edit. Change the email here if the admin ever changes.
create or replace function public.is_roster_admin()
returns boolean
language sql
stable
as $$
  select coalesce(lower(auth.jwt() ->> 'email') = 'busandcode@gmail.com', false)
$$;

-- 2. One row per service date (every Tuesday, Thursday and Sunday that has assignments).
create table if not exists public.roster_services (
  service_date date primary key,
  plan jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- 3. Settings, e.g. the team list under key 'people'.
create table if not exists public.roster_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);

-- 4. Row Level Security: public read, admin-only write.
alter table public.roster_services enable row level security;
alter table public.roster_settings enable row level security;

drop policy if exists "Anyone can view services" on public.roster_services;
drop policy if exists "Admin inserts services" on public.roster_services;
drop policy if exists "Admin updates services" on public.roster_services;
drop policy if exists "Admin deletes services" on public.roster_services;
create policy "Anyone can view services" on public.roster_services for select to anon, authenticated using (true);
create policy "Admin inserts services" on public.roster_services for insert to authenticated with check (public.is_roster_admin());
create policy "Admin updates services" on public.roster_services for update to authenticated using (public.is_roster_admin()) with check (public.is_roster_admin());
create policy "Admin deletes services" on public.roster_services for delete to authenticated using (public.is_roster_admin());

drop policy if exists "Anyone can view settings" on public.roster_settings;
drop policy if exists "Admin inserts settings" on public.roster_settings;
drop policy if exists "Admin updates settings" on public.roster_settings;
drop policy if exists "Admin deletes settings" on public.roster_settings;
create policy "Anyone can view settings" on public.roster_settings for select to anon, authenticated using (true);
create policy "Admin inserts settings" on public.roster_settings for insert to authenticated with check (public.is_roster_admin());
create policy "Admin updates settings" on public.roster_settings for update to authenticated using (public.is_roster_admin()) with check (public.is_roster_admin());
create policy "Admin deletes settings" on public.roster_settings for delete to authenticated using (public.is_roster_admin());

grant select on public.roster_services, public.roster_settings to anon, authenticated;
grant insert, update, delete on public.roster_services, public.roster_settings to authenticated;

-- 5. Keep updated_at current.
create or replace function public.roster_touch()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;
drop trigger if exists roster_services_touch on public.roster_services;
create trigger roster_services_touch before update on public.roster_services for each row execute function public.roster_touch();
drop trigger if exists roster_settings_touch on public.roster_settings;
create trigger roster_settings_touch before update on public.roster_settings for each row execute function public.roster_touch();

-- 6. Live updates: viewers' pages refresh by themselves when the roster changes.
do $$
begin
  begin alter publication supabase_realtime add table public.roster_services; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.roster_settings; exception when duplicate_object then null; end;
end $$;

-- 7. Starting team list (only if none is saved yet).
insert into public.roster_settings (key, value) values (
  'people',
  '["Inioluwa","Dada","Seyi","Ayomide","Deborah","Tolu","Daniel Abiodun","Ayanfe","Pelumi Evang","Joy","Torere","Andrew"]'::jsonb
) on conflict (key) do nothing;
