-- Pet Sitter Vault — Supabase schema
-- Run this in Supabase Dashboard → SQL Editor

-- Vault data (one row per owner)
create table if not exists public.vaults (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null unique,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- Unique sitter share links
create table if not exists public.sitter_links (
  id uuid primary key default gen_random_uuid(),
  vault_id uuid references public.vaults(id) on delete cascade not null,
  token text unique not null,
  label text,
  revoked boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists sitter_links_token_idx on public.sitter_links(token);

alter table public.vaults enable row level security;
alter table public.sitter_links enable row level security;

-- Owners: full access to their vault
create policy "vaults_select_own"
  on public.vaults for select
  using (auth.uid() = user_id);

create policy "vaults_insert_own"
  on public.vaults for insert
  with check (auth.uid() = user_id);

create policy "vaults_update_own"
  on public.vaults for update
  using (auth.uid() = user_id);

create policy "vaults_delete_own"
  on public.vaults for delete
  using (auth.uid() = user_id);

-- Owners: manage sitter links for their vault
create policy "sitter_links_select_own"
  on public.sitter_links for select
  using (
    vault_id in (select id from public.vaults where user_id = auth.uid())
  );

create policy "sitter_links_insert_own"
  on public.sitter_links for insert
  with check (
    vault_id in (select id from public.vaults where user_id = auth.uid())
  );

create policy "sitter_links_update_own"
  on public.sitter_links for update
  using (
    vault_id in (select id from public.vaults where user_id = auth.uid())
  );

create policy "sitter_links_delete_own"
  on public.sitter_links for delete
  using (
    vault_id in (select id from public.vaults where user_id = auth.uid())
  );

-- Sitter read (no login): returns vault JSON by token
create or replace function public.get_vault_by_sitter_token(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_data jsonb;
begin
  select v.data into v_data
  from public.vaults v
  inner join public.sitter_links sl on sl.vault_id = v.id
  where sl.token = p_token and sl.revoked = false;

  if v_data is null then
    raise exception 'Invalid or revoked sitter link';
  end if;

  return v_data;
end;
$$;

-- Sitter write (no login): only task/checkbox progress
create or replace function public.update_sitter_progress(p_token text, p_progress jsonb)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id uuid;
  v_data jsonb;
begin
  select v.id, v.data into v_id, v_data
  from public.vaults v
  inner join public.sitter_links sl on sl.vault_id = v.id
  where sl.token = p_token and sl.revoked = false;

  if v_id is null then
    raise exception 'Invalid or revoked sitter link';
  end if;

  v_data := v_data
    || jsonb_build_object('tripProgress', coalesce(p_progress->'tripProgress', v_data->'tripProgress', '{}'::jsonb))
    || jsonb_build_object('cbStates', coalesce(p_progress->'cbStates', v_data->'cbStates', '[]'::jsonb))
    || jsonb_build_object('snapshotState', coalesce(p_progress->'snapshotState', v_data->'snapshotState', '[]'::jsonb));

  update public.vaults
  set data = v_data, updated_at = now()
  where id = v_id;
end;
$$;

grant execute on function public.get_vault_by_sitter_token(text) to anon, authenticated;
grant execute on function public.update_sitter_progress(text, jsonb) to anon, authenticated;
