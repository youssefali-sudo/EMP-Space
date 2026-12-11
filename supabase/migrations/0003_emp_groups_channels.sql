-- EMP Space groups and channels schema draft
-- Depends on 0002_emp_social_messaging.sql. Review and test before applying.

create extension if not exists pgcrypto;

create table if not exists public.emp_spaces (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('group','channel')),
  name text not null check (length(trim(name)) between 2 and 80),
  description text not null default '',
  username text unique,
  visibility text not null default 'public' check (visibility in ('public','private')),
  owner_id uuid not null references auth.users(id),
  linked_conversation_id uuid references public.emp_conversations(id) on delete set null,
  member_count_hint bigint not null default 1 check (member_count_hint >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists emp_spaces_discovery_idx
  on public.emp_spaces(kind,visibility,created_at desc);

create table if not exists public.emp_space_members (
  space_id uuid not null references public.emp_spaces(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('owner','admin','moderator','member')),
  status text not null default 'active' check (status in ('active','pending','banned')),
  joined_at timestamptz not null default now(),
  muted_until timestamptz,
  primary key(space_id,user_id)
);
create index if not exists emp_space_members_user_idx on public.emp_space_members(user_id,joined_at desc);

create table if not exists public.emp_space_posts (
  id uuid primary key default gen_random_uuid(),
  space_id uuid not null references public.emp_spaces(id) on delete cascade,
  author_id uuid not null references auth.users(id) on delete cascade,
  body text not null default '',
  media_metadata jsonb not null default '[]'::jsonb,
  pinned_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (length(body)<=12000),
  check (jsonb_typeof(media_metadata)='array'),
  check (length(body)>0 or jsonb_array_length(media_metadata)>0)
);
create index if not exists emp_space_posts_recent_idx on public.emp_space_posts(space_id,created_at desc);

create table if not exists public.emp_space_invites (
  id uuid primary key default gen_random_uuid(),
  space_id uuid not null references public.emp_spaces(id) on delete cascade,
  token_hash text not null unique,
  created_by uuid not null references auth.users(id),
  max_uses integer check (max_uses is null or max_uses>0),
  uses integer not null default 0 check (uses>=0),
  expires_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists emp_space_invites_space_idx on public.emp_space_invites(space_id);

create table if not exists public.emp_space_reports (
  id uuid primary key default gen_random_uuid(),
  space_id uuid not null references public.emp_spaces(id) on delete cascade,
  reporter_id uuid not null references auth.users(id),
  reason text not null check (reason in ('spam','harassment','unsafe_content','impersonation','other')),
  details text not null default '',
  created_at timestamptz not null default now(),
  check (length(details)<=3000)
);

create or replace function public.emp_is_space_member(p_space uuid)
returns boolean
language sql stable security definer
set search_path=public
as $$
  select exists(select 1 from public.emp_space_members m
    where m.space_id=p_space and m.user_id=auth.uid() and m.status='active');
$$;

create or replace function public.emp_is_space_moderator(p_space uuid)
returns boolean
language sql stable security definer
set search_path=public
as $$
  select exists(select 1 from public.emp_space_members m
    where m.space_id=p_space and m.user_id=auth.uid()
      and m.status='active' and m.role in ('owner','admin','moderator'));
$$;

alter table public.emp_spaces enable row level security;
alter table public.emp_space_members enable row level security;
alter table public.emp_space_posts enable row level security;
alter table public.emp_space_invites enable row level security;
alter table public.emp_space_reports enable row level security;

drop policy if exists "discover public spaces or read member spaces" on public.emp_spaces;
create policy "discover public spaces or read member spaces" on public.emp_spaces
for select to authenticated using (
  (visibility='public' and not public.emp_is_blocked(owner_id))
  or public.emp_is_space_member(id)
);
drop policy if exists "read space members" on public.emp_space_members;
create policy "read space members" on public.emp_space_members
for select to authenticated using (public.emp_is_space_member(space_id));
-- Member writes are performed through trusted RPCs only.

drop policy if exists "read posts in joined spaces" on public.emp_space_posts;
create policy "read posts in joined spaces" on public.emp_space_posts
for select to authenticated using (public.emp_is_space_member(space_id));
drop policy if exists "moderators publish space posts" on public.emp_space_posts;
create policy "moderators publish space posts" on public.emp_space_posts
for insert to authenticated with check (
  author_id=auth.uid() and public.emp_is_space_moderator(space_id)
);
drop policy if exists "authors or moderators edit space posts" on public.emp_space_posts;
create policy "authors or moderators edit space posts" on public.emp_space_posts
for update to authenticated using (
  author_id=auth.uid() or public.emp_is_space_moderator(space_id)
) with check (
  author_id=auth.uid() or public.emp_is_space_moderator(space_id)
);
drop policy if exists "authors or moderators delete space posts" on public.emp_space_posts;
create policy "authors or moderators delete space posts" on public.emp_space_posts
for delete to authenticated using (
  author_id=auth.uid() or public.emp_is_space_moderator(space_id)
);

drop policy if exists "moderators read space invites" on public.emp_space_invites;
create policy "moderators read space invites" on public.emp_space_invites
for select to authenticated using (public.emp_is_space_moderator(space_id));
drop policy if exists "members report spaces" on public.emp_space_reports;
create policy "members report spaces" on public.emp_space_reports
for insert to authenticated with check (reporter_id=auth.uid());
drop policy if exists "read own space reports" on public.emp_space_reports;
create policy "read own space reports" on public.emp_space_reports
for select to authenticated using (reporter_id=auth.uid());

create or replace function public.emp_create_space(
  p_kind text,p_name text,p_description text default '',p_visibility text default 'public'
)
returns uuid
language plpgsql
security definer
set search_path=public,auth
as $$
declare v_user uuid:=auth.uid(); v_space uuid;
begin
  if v_user is null then raise exception 'authentication_required'; end if;
  if p_kind not in ('group','channel') then raise exception 'invalid_space_kind'; end if;
  if p_visibility not in ('public','private') then raise exception 'invalid_visibility'; end if;
  if length(trim(coalesce(p_name,''))) not between 2 and 80 then raise exception 'invalid_space_name'; end if;
  insert into public.emp_spaces(kind,name,description,visibility,owner_id)
  values(p_kind,trim(p_name),left(coalesce(p_description,''),2000),p_visibility,v_user)
  returning id into v_space;
  insert into public.emp_space_members(space_id,user_id,role,status)
  values(v_space,v_user,'owner','active');
  return v_space;
end;
$$;

create or replace function public.emp_join_public_space(p_space uuid)
returns boolean
language plpgsql
security definer
set search_path=public,auth
as $$
declare v_user uuid:=auth.uid(); v_visibility text; v_owner uuid;
begin
  if v_user is null then raise exception 'authentication_required'; end if;
  select visibility,owner_id into v_visibility,v_owner from public.emp_spaces where id=p_space for update;
  if not found or v_visibility<>'public' then raise exception 'space_not_joinable'; end if;
  if public.emp_is_blocked(v_owner) then raise exception 'space_not_joinable'; end if;
  insert into public.emp_space_members(space_id,user_id,role,status)
  values(p_space,v_user,'member','active')
  on conflict(space_id,user_id) do update set status='active';
  update public.emp_spaces set member_count_hint=(
    select count(*) from public.emp_space_members where space_id=p_space and status='active'
  ) where id=p_space;
  return true;
end;
$$;

create or replace function public.emp_create_space_invite(p_space uuid,p_max_uses integer default null,p_expires_at timestamptz default null)
returns text
language plpgsql
security definer
set search_path=public,auth
as $$
declare v_user uuid:=auth.uid(); v_token text; v_hash text;
begin
  if v_user is null then raise exception 'authentication_required'; end if;
  if not public.emp_is_space_moderator(p_space) then raise exception 'moderator_required'; end if;
  if p_max_uses is not null and p_max_uses<1 then raise exception 'invalid_max_uses'; end if;
  if p_expires_at is not null and p_expires_at<=now() then raise exception 'invalid_expiry'; end if;
  v_token:=encode(gen_random_bytes(24),'hex');
  v_hash:=encode(digest(v_token,'sha256'),'hex');
  insert into public.emp_space_invites(space_id,token_hash,created_by,max_uses,expires_at)
  values(p_space,v_hash,v_user,p_max_uses,p_expires_at);
  return v_token;
end;
$$;

create or replace function public.emp_join_space_with_invite(p_token text)
returns uuid
language plpgsql
security definer
set search_path=public,auth
as $$
declare v_user uuid:=auth.uid(); v_space uuid;
begin
  if v_user is null then raise exception 'authentication_required'; end if;
  if p_token is null or length(p_token)<>48 then raise exception 'invalid_invite'; end if;
  select i.space_id into v_space
  from public.emp_space_invites i
  where i.token_hash=encode(digest(p_token,'sha256'),'hex')
    and i.revoked_at is null
    and (i.expires_at is null or i.expires_at>now())
    and (i.max_uses is null or i.uses<i.max_uses)
  for update;
  if v_space is null then raise exception 'invite_unavailable'; end if;
  if exists(select 1 from public.emp_space_members m where m.space_id=v_space and m.user_id=v_user and m.status='banned') then
    raise exception 'membership_blocked';
  end if;
  insert into public.emp_space_members(space_id,user_id,role,status)
  values(v_space,v_user,'member','active')
  on conflict(space_id,user_id) do update set status='active';
  update public.emp_space_invites set uses=uses+1
    where token_hash=encode(digest(p_token,'sha256'),'hex');
  update public.emp_spaces set member_count_hint=(
    select count(*) from public.emp_space_members where space_id=v_space and status='active'
  ) where id=v_space;
  return v_space;
end;
$$;

create or replace function public.emp_leave_space(p_space uuid)
returns boolean
language plpgsql
security definer
set search_path=public,auth
as $$
declare v_user uuid:=auth.uid();
begin
  if v_user is null then raise exception 'authentication_required'; end if;
  if exists(select 1 from public.emp_space_members where space_id=p_space and user_id=v_user and role='owner') then
    raise exception 'owner_must_transfer_or_delete_space';
  end if;
  delete from public.emp_space_members where space_id=p_space and user_id=v_user;
  update public.emp_spaces set member_count_hint=(
    select count(*) from public.emp_space_members where space_id=p_space and status='active'
  ) where id=p_space;
  return found;
end;
$$;

revoke all on function public.emp_is_space_member(uuid) from public,anon;
grant execute on function public.emp_is_space_member(uuid) to authenticated;
revoke all on function public.emp_is_space_moderator(uuid) from public,anon;
grant execute on function public.emp_is_space_moderator(uuid) to authenticated;
revoke all on function public.emp_create_space(text,text,text,text) from public,anon;
grant execute on function public.emp_create_space(text,text,text,text) to authenticated;
revoke all on function public.emp_join_public_space(uuid) from public,anon;
grant execute on function public.emp_join_public_space(uuid) to authenticated;
revoke all on function public.emp_create_space_invite(uuid,integer,timestamptz) from public,anon;
grant execute on function public.emp_create_space_invite(uuid,integer,timestamptz) to authenticated;
revoke all on function public.emp_join_space_with_invite(text) from public,anon;
grant execute on function public.emp_join_space_with_invite(text) to authenticated;
revoke all on function public.emp_leave_space(uuid) from public,anon;
grant execute on function public.emp_leave_space(uuid) to authenticated;

-- Channel comments/discussion threads can be connected to an EMP group in a later migration.
-- Storage, realtime, push, admin audit log, and advanced moderation workflows remain separate.
