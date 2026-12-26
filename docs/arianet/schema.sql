-- Lexicon Realms cloud schema for Arianet BaaS (PostgreSQL)
-- Paste this whole file into the project's SQL Editor and run it once.
-- It is idempotent and safe to run again.

create table if not exists public.profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_documents (
  user_id uuid not null references auth.users (id) on delete cascade,
  doc_key text not null check (doc_key in ('profile', 'srs', 'vocabulary', 'reader', 'settings')),
  payload jsonb not null default '{}'::jsonb,
  version bigint not null default 1 check (version > 0),
  client_id text not null default '',
  updated_at timestamptz not null default now(),
  primary key (user_id, doc_key)
);

alter table public.profiles enable row level security;
alter table public.user_documents enable row level security;

drop policy if exists "profiles: owner full access" on public.profiles;
create policy "profiles: owner full access" on public.profiles
  for all
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "user_documents: owner full access" on public.user_documents;
create policy "user_documents: owner full access" on public.user_documents
  for all
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists user_documents_set_updated_at on public.user_documents;
create trigger user_documents_set_updated_at
  before update on public.user_documents
  for each row execute function public.set_updated_at();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (user_id)
  values (new.id)
  on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

revoke all on public.profiles from anon;
revoke all on public.user_documents from anon;
grant select, insert, update, delete on public.profiles to authenticated;
grant select, insert, update, delete on public.user_documents to authenticated;
