-- EMP Space core social + messaging schema (migration draft)
-- Apply only after reviewing in a disposable Supabase project.
-- This migration creates data structures and authorization policies; it does not
-- connect the current browser prototype or enable realtime/push/media services.

create extension if not exists pgcrypto;

create table if not exists public.emp_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  username text not null,
  display_name text not null default '',
  bio text not null default '',
  avatar_path text,
  cover_path text,
  is_private boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint emp_username_format check (username ~ '^[a-zA-Z0-9_]{3,24}$')
);
create unique index if not exists emp_profiles_username_lower_uq
  on public.emp_profiles(lower(username));

create table if not exists public.emp_follows (
  follower_id uuid not null references auth.users(id) on delete cascade,
  followed_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'accepted' check (status in ('pending','accepted')),
  created_at timestamptz not null default now(),
  primary key(follower_id,followed_id),
  check (follower_id <> followed_id)
);
create index if not exists emp_follows_followed_idx on public.emp_follows(followed_id,status);

create table if not exists public.emp_posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references auth.users(id) on delete cascade,
  body text not null default '',
  audience text not null default 'public' check (audience in ('public','followers','private')),
  reply_to uuid references public.emp_posts(id) on delete set null,
  quote_of uuid references public.emp_posts(id) on delete set null,
  content_warning text,
  edited_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (length(body) <= 10000),
  check (length(body) > 0 or reply_to is not null or quote_of is not null)
);
create index if not exists emp_posts_author_date_idx on public.emp_posts(author_id,created_at desc);
create index if not exists emp_posts_public_date_idx on public.emp_posts(created_at desc) where audience='public';

create table if not exists public.emp_post_reactions (
  post_id uuid not null references public.emp_posts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  reaction text not null default 'like' check (reaction in ('like','love','laugh','wow','support')),
  created_at timestamptz not null default now(),
  primary key(post_id,user_id)
);

create table if not exists public.emp_bookmarks (
  post_id uuid not null references public.emp_posts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(post_id,user_id)
);

create table if not exists public.emp_blocks (
  blocker_id uuid not null references auth.users(id) on delete cascade,
  blocked_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(blocker_id,blocked_id),
  check (blocker_id <> blocked_id)
);

create table if not exists public.emp_conversations (
  id uuid primary key default gen_random_uuid(),
  kind text not null default 'direct' check (kind in ('direct','group')),
  title text,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.emp_conversation_members (
  conversation_id uuid not null references public.emp_conversations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('owner','admin','member')),
  joined_at timestamptz not null default now(),
  last_read_at timestamptz,
  muted_until timestamptz,
  primary key(conversation_id,user_id)
);
create index if not exists emp_conversation_members_user_idx
  on public.emp_conversation_members(user_id,joined_at desc);

create table if not exists public.emp_messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.emp_conversations(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  body text not null default '',
  reply_to uuid references public.emp_messages(id) on delete set null,
  attachment_metadata jsonb not null default '[]'::jsonb,
  edited_at timestamptz,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  check (length(body) <= 20000),
  check (jsonb_typeof(attachment_metadata)='array'),
  check (length(body)>0 or jsonb_array_length(attachment_metadata)>0)
);
create index if not exists emp_messages_conversation_date_idx
  on public.emp_messages(conversation_id,created_at desc);

create table if not exists public.emp_reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references auth.users(id) on delete cascade,
  target_user_id uuid references auth.users(id) on delete set null,
  post_id uuid references public.emp_posts(id) on delete cascade,
  message_id uuid references public.emp_messages(id) on delete cascade,
  reason text not null check (reason in ('spam','harassment','impersonation','unsafe_content','other')),
  details text not null default '',
  status text not null default 'open' check (status in ('open','reviewing','resolved','dismissed')),
  created_at timestamptz not null default now(),
  check (num_nonnulls(target_user_id,post_id,message_id)=1),
  check (reporter_id <> target_user_id)
);

-- Helper predicates centralize block and follower visibility rules.
create or replace function public.emp_is_blocked(p_user uuid)
returns boolean
language sql stable security definer
set search_path=public
as $$
  select exists (
    select 1 from public.emp_blocks b
    where (b.blocker_id=auth.uid() and b.blocked_id=p_user)
       or (b.blocker_id=p_user and b.blocked_id=auth.uid())
  );
$$;

create or replace function public.emp_is_conversation_member(p_conversation uuid)
returns boolean
language sql stable security definer
set search_path=public
as $
  select exists (
    select 1 from public.emp_conversation_members m
    where m.conversation_id=p_conversation and m.user_id=auth.uid()
  );
$;

alter table public.emp_profiles enable row level security;
alter table public.emp_follows enable row level security;
alter table public.emp_posts enable row level security;
alter table public.emp_post_reactions enable row level security;
alter table public.emp_bookmarks enable row level security;
alter table public.emp_blocks enable row level security;
alter table public.emp_conversations enable row level security;
alter table public.emp_conversation_members enable row level security;
alter table public.emp_messages enable row level security;
alter table public.emp_reports enable row level security;

drop policy if exists "profiles visible unless blocked" on public.emp_profiles;
create policy "profiles visible unless blocked" on public.emp_profiles
for select to authenticated using (
  user_id=auth.uid()
  or (not public.emp_is_blocked(user_id) and (
    not is_private or exists (
      select 1 from public.emp_follows f
      where f.follower_id=auth.uid() and f.followed_id=user_id and f.status='accepted'
    )
  ))
);
drop policy if exists "users create own profile" on public.emp_profiles;
create policy "users create own profile" on public.emp_profiles
for insert to authenticated with check (user_id=auth.uid());
drop policy if exists "users update own profile" on public.emp_profiles;
create policy "users update own profile" on public.emp_profiles
for update to authenticated using (user_id=auth.uid()) with check (user_id=auth.uid());

drop policy if exists "read follows involving self" on public.emp_follows;
create policy "read follows involving self" on public.emp_follows
for select to authenticated using (follower_id=auth.uid() or followed_id=auth.uid());
drop policy if exists "follow from self" on public.emp_follows;
create policy "follow from self" on public.emp_follows
for insert to authenticated with check (follower_id=auth.uid() and not public.emp_is_blocked(followed_id));
drop policy if exists "unfollow or decide request" on public.emp_follows;
create policy "unfollow or decide request" on public.emp_follows
for delete to authenticated using (follower_id=auth.uid() or followed_id=auth.uid());
drop policy if exists "follow target accepts request" on public.emp_follows;
create policy "follow target accepts request" on public.emp_follows
for update to authenticated using (followed_id=auth.uid()) with check (followed_id=auth.uid());

drop policy if exists "read visible posts" on public.emp_posts;
create policy "read visible posts" on public.emp_posts
for select to authenticated using (
  not public.emp_is_blocked(author_id) and (
    author_id=auth.uid()
    or (audience='public' and not coalesce((select p.is_private from public.emp_profiles p where p.user_id=author_id),false))
    or (audience='followers' and exists (
      select 1 from public.emp_follows f where f.follower_id=auth.uid()
      and f.followed_id=author_id and f.status='accepted'
    ))
    or exists (
      select 1 from public.emp_follows f where f.follower_id=auth.uid()
      and f.followed_id=author_id and f.status='accepted'
    )
  )
);
drop policy if exists "create own posts" on public.emp_posts;
create policy "create own posts" on public.emp_posts
for insert to authenticated with check (author_id=auth.uid());
drop policy if exists "edit own posts" on public.emp_posts;
create policy "edit own posts" on public.emp_posts
for update to authenticated using (author_id=auth.uid()) with check (author_id=auth.uid());
drop policy if exists "delete own posts" on public.emp_posts;
create policy "delete own posts" on public.emp_posts
for delete to authenticated using (author_id=auth.uid());

drop policy if exists "read reactions on visible posts" on public.emp_post_reactions;
create policy "read reactions on visible posts" on public.emp_post_reactions
for select to authenticated using (exists(select 1 from public.emp_posts p where p.id=post_id));
drop policy if exists "react as self" on public.emp_post_reactions;
create policy "react as self" on public.emp_post_reactions
for insert to authenticated with check (user_id=auth.uid() and exists(select 1 from public.emp_posts p where p.id=post_id));
drop policy if exists "remove own reaction" on public.emp_post_reactions;
create policy "remove own reaction" on public.emp_post_reactions
for delete to authenticated using (user_id=auth.uid());

drop policy if exists "read own bookmarks" on public.emp_bookmarks;
create policy "read own bookmarks" on public.emp_bookmarks
for select to authenticated using (user_id=auth.uid());
drop policy if exists "create own bookmarks" on public.emp_bookmarks;
create policy "create own bookmarks" on public.emp_bookmarks
for insert to authenticated with check (user_id=auth.uid() and exists(select 1 from public.emp_posts p where p.id=post_id));
drop policy if exists "delete own bookmarks" on public.emp_bookmarks;
create policy "delete own bookmarks" on public.emp_bookmarks
for delete to authenticated using (user_id=auth.uid());

drop policy if exists "read own blocks" on public.emp_blocks;
create policy "read own blocks" on public.emp_blocks
for select to authenticated using (blocker_id=auth.uid());
drop policy if exists "create own blocks" on public.emp_blocks;
create policy "create own blocks" on public.emp_blocks
for insert to authenticated with check (blocker_id=auth.uid());
drop policy if exists "remove own blocks" on public.emp_blocks;
create policy "remove own blocks" on public.emp_blocks
for delete to authenticated using (blocker_id=auth.uid());

drop policy if exists "read conversations if member" on public.emp_conversations;
create policy "read conversations if member" on public.emp_conversations
for select to authenticated using (public.emp_is_conversation_member(id));
drop policy if exists "read own memberships in conversations" on public.emp_conversation_members;
create policy "read own memberships in conversations" on public.emp_conversation_members
for select to authenticated using (
  user_id=auth.uid() or public.emp_is_conversation_member(conversation_id)
);
-- Membership inserts are intentionally restricted to trusted RPCs/admin workflows.

drop policy if exists "read messages as conversation member" on public.emp_messages;
create policy "read messages as conversation member" on public.emp_messages
for select to authenticated using (
  public.emp_is_conversation_member(conversation_id)
);
drop policy if exists "send messages as self" on public.emp_messages;
create policy "send messages as self" on public.emp_messages
for insert to authenticated with check (
  sender_id=auth.uid()
  and exists(select 1 from public.emp_conversation_members m where m.conversation_id=conversation_id and m.user_id=auth.uid())
);
drop policy if exists "edit own messages" on public.emp_messages;
create policy "edit own messages" on public.emp_messages
for update to authenticated using (sender_id=auth.uid()) with check (sender_id=auth.uid());
drop policy if exists "delete own messages" on public.emp_messages;
create policy "delete own messages" on public.emp_messages
for delete to authenticated using (sender_id=auth.uid());

drop policy if exists "create own reports" on public.emp_reports;
create policy "create own reports" on public.emp_reports
for insert to authenticated with check (reporter_id=auth.uid());
drop policy if exists "read own reports" on public.emp_reports;
create policy "read own reports" on public.emp_reports
for select to authenticated using (reporter_id=auth.uid());

-- Create or reuse a direct conversation without exposing participant insertion.
create or replace function public.emp_start_direct_conversation(p_other_user uuid)
returns uuid
language plpgsql
security definer
set search_path=public,auth
as $$
declare
  v_me uuid := auth.uid();
  v_conversation uuid;
begin
  if v_me is null then raise exception 'authentication_required'; end if;
  if p_other_user is null or p_other_user=v_me then raise exception 'invalid_recipient'; end if;
  if exists(select 1 from public.emp_blocks b where
    (b.blocker_id=v_me and b.blocked_id=p_other_user) or
    (b.blocker_id=p_other_user and b.blocked_id=v_me)) then
    raise exception 'conversation_not_allowed';
  end if;

  perform pg_advisory_xact_lock(hashtextextended(
    least(v_me::text,p_other_user::text)||':'||greatest(v_me::text,p_other_user::text),0
  ));

  select c.id into v_conversation
  from public.emp_conversations c
  where c.kind='direct'
    and exists(select 1 from public.emp_conversation_members m where m.conversation_id=c.id and m.user_id=v_me)
    and exists(select 1 from public.emp_conversation_members m where m.conversation_id=c.id and m.user_id=p_other_user)
    and (select count(*) from public.emp_conversation_members m where m.conversation_id=c.id)=2
  limit 1;
  if v_conversation is not null then return v_conversation; end if;

  insert into public.emp_conversations(kind,created_by)
  values('direct',v_me) returning id into v_conversation;
  insert into public.emp_conversation_members(conversation_id,user_id,role)
  values(v_conversation,v_me,'owner'),(v_conversation,p_other_user,'member');
  return v_conversation;
end;
$$;

revoke all on function public.emp_is_blocked(uuid) from public,anon;
grant execute on function public.emp_is_blocked(uuid) to authenticated;
revoke all on function public.emp_is_conversation_member(uuid) from public,anon;
grant execute on function public.emp_is_conversation_member(uuid) to authenticated;
revoke all on function public.emp_start_direct_conversation(uuid) from public,anon;
grant execute on function public.emp_start_direct_conversation(uuid) to authenticated;

-- Not included: storage buckets/policies, realtime publication, push, group admin
-- RPCs, channel tables, E2EE, moderation console, or message delivery receipts.
