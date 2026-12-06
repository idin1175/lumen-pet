-- Kan account data schema. Run once in the Supabase SQL Editor.
-- Public client roles receive no table grants. Firebase Functions uses the
-- Supabase secret key only on the server and filters every operation by UID.

create extension if not exists pgcrypto;

create table if not exists public.kan_profiles (
  id uuid primary key default gen_random_uuid(),
  owner_uid text not null,
  profile_number integer not null check (profile_number between 1 and 20),
  public_id text generated always as ('user_' || lpad(profile_number::text, 3, '0')) stored,
  display_name text not null check (char_length(btrim(display_name)) between 1 and 32),
  preferences jsonb not null default '{}'::jsonb check (jsonb_typeof(preferences) = 'object'),
  created_at timestamptz not null default now(),
  constraint kan_profiles_owner_number_unique unique (owner_uid, profile_number),
  constraint kan_profiles_owner_public_id_unique unique (owner_uid, public_id),
  constraint kan_profiles_id_owner_unique unique (id, owner_uid)
);

create table if not exists public.kan_memories (
  id uuid primary key default gen_random_uuid(),
  owner_uid text not null,
  profile_id uuid not null,
  content text not null check (char_length(btrim(content)) between 1 and 1200),
  created_at timestamptz not null default now(),
  constraint kan_memories_profile_owner_fk
    foreign key (profile_id, owner_uid)
    references public.kan_profiles(id, owner_uid) on delete cascade
);

create table if not exists public.kan_conversation_turns (
  id uuid primary key default gen_random_uuid(),
  owner_uid text not null,
  profile_id uuid not null,
  user_text text not null check (char_length(btrim(user_text)) between 1 and 4000),
  assistant_text text not null check (char_length(btrim(assistant_text)) between 1 and 4000),
  created_at timestamptz not null default now(),
  constraint kan_turns_profile_owner_fk
    foreign key (profile_id, owner_uid)
    references public.kan_profiles(id, owner_uid) on delete cascade
);

create index if not exists kan_profiles_owner_idx on public.kan_profiles(owner_uid, profile_number);
create index if not exists kan_memories_owner_profile_created_idx on public.kan_memories(owner_uid, profile_id, created_at desc);
create index if not exists kan_turns_owner_profile_created_idx on public.kan_conversation_turns(owner_uid, profile_id, created_at desc);

alter table public.kan_profiles enable row level security;
alter table public.kan_memories enable row level security;
alter table public.kan_conversation_turns enable row level security;

revoke all on public.kan_profiles, public.kan_memories, public.kan_conversation_turns from public, anon, authenticated;
grant select, insert, update, delete on public.kan_profiles, public.kan_memories, public.kan_conversation_turns to service_role;

create or replace function public.kan_create_profile(p_owner_uid text, p_display_name text)
returns public.kan_profiles
language plpgsql
security definer
set search_path = ''
as $$
declare
  next_number integer;
  created_profile public.kan_profiles;
begin
  if p_owner_uid is null or char_length(p_owner_uid) < 1 or char_length(p_owner_uid) > 128 then
    raise exception using errcode = '22023', message = 'Invalid account identifier';
  end if;
  if p_display_name is null or char_length(btrim(p_display_name)) < 1 or char_length(btrim(p_display_name)) > 32 then
    raise exception using errcode = '22023', message = 'Invalid display name';
  end if;

  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(p_owner_uid, 0));
  select coalesce(max(profile_number), 0) + 1
    into next_number
    from public.kan_profiles
    where owner_uid = p_owner_uid;

  if next_number > 20 then
    raise exception using errcode = '54000', message = 'Profile limit reached';
  end if;

  insert into public.kan_profiles(owner_uid, profile_number, display_name)
    values (p_owner_uid, next_number, btrim(p_display_name))
    returning * into created_profile;
  return created_profile;
end;
$$;

revoke all on function public.kan_create_profile(text, text) from public, anon, authenticated;
grant execute on function public.kan_create_profile(text, text) to service_role;
