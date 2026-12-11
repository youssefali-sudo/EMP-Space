-- EMP Space media metadata and attachment authorization draft.
-- Depends on migrations 0002 and 0003. Review and test before applying.
-- Storage bucket provisioning and upload signing remain explicit deployment steps.

create table if not exists public.emp_media_assets (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  bucket_id text not null default 'emp-media' check (bucket_id='emp-media'),
  object_path text not null unique,
  original_filename text not null,
  content_type text not null,
  size_bytes bigint not null check (size_bytes > 0 and size_bytes <= 262144000),
  checksum_sha256 text,
  width_px integer check (width_px is null or width_px between 1 and 50000),
  height_px integer check (height_px is null or height_px between 1 and 50000),
  duration_seconds numeric(12,3) check (duration_seconds is null or duration_seconds >= 0),
  status text not null default 'pending'
    check (status in ('pending','ready','quarantined','deleted')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  expires_at timestamptz,
  constraint emp_media_path_owner_prefix check (
    object_path like owner_id::text || '/%'
    and length(object_path) between 40 and 700
    and position('..' in object_path)=0
  ),
  constraint emp_media_filename_length check (
    length(original_filename) between 1 and 255
  ),
  constraint emp_media_checksum_format check (
    checksum_sha256 is null or checksum_sha256 ~ '^[a-fA-F0-9]{64}$'
  )
);
create index if not exists emp_media_owner_recent_idx
  on public.emp_media_assets(owner_id,created_at desc);
create index if not exists emp_media_status_idx
  on public.emp_media_assets(status,created_at);

create table if not exists public.emp_media_attachments (
  id uuid primary key default gen_random_uuid(),
  media_id uuid not null references public.emp_media_assets(id) on delete cascade,
  attached_by uuid not null references auth.users(id) on delete cascade,
  post_id uuid references public.emp_posts(id) on delete cascade,
  message_id uuid references public.emp_messages(id) on delete cascade,
  space_post_id uuid references public.emp_space_posts(id) on delete cascade,
  position integer not null default 0 check (position between 0 and 99),
  caption text not null default '',
  created_at timestamptz not null default now(),
  constraint emp_media_one_parent check (
    num_nonnulls(post_id,message_id,space_post_id)=1
  ),
  constraint emp_media_caption_length check (length(caption)<=2000),
  unique(media_id,post_id),
  unique(media_id,message_id),
  unique(media_id,space_post_id)
);
create index if not exists emp_media_attachments_post_idx
  on public.emp_media_attachments(post_id,position) where post_id is not null;
create index if not exists emp_media_attachments_message_idx
  on public.emp_media_attachments(message_id,position) where message_id is not null;
create index if not exists emp_media_attachments_space_post_idx
  on public.emp_media_attachments(space_post_id,position) where space_post_id is not null;

alter table public.emp_media_assets enable row level security;
alter table public.emp_media_attachments enable row level security;

-- Users can register only objects under their own UUID folder.
drop policy if exists "users register own media metadata" on public.emp_media_assets;
create policy "users register own media metadata" on public.emp_media_assets
for insert to authenticated with check (
  owner_id=auth.uid()
  and object_path like auth.uid()::text || '/%'
  and status='pending'
);
drop policy if exists "users read accessible media metadata" on public.emp_media_assets;
create policy "users read accessible media metadata" on public.emp_media_assets
for select to authenticated using (
  owner_id=auth.uid()
  or exists (
    select 1 from public.emp_media_attachments a
    where a.media_id=id and (
      (a.post_id is not null and exists(select 1 from public.emp_posts p where p.id=a.post_id))
      or (a.message_id is not null and exists(select 1 from public.emp_messages m where m.id=a.message_id))
      or (a.space_post_id is not null and exists(select 1 from public.emp_space_posts sp where sp.id=a.space_post_id))
    )
  )
);
-- Only trusted server-side processing may mark assets ready/quarantined/deleted.
-- No client UPDATE or DELETE policy is intentionally provided.

drop policy if exists "read attachments with parent access" on public.emp_media_attachments;
create policy "read attachments with parent access" on public.emp_media_attachments
for select to authenticated using (
  attached_by=auth.uid()
  or (post_id is not null and exists(select 1 from public.emp_posts p where p.id=post_id))
  or (message_id is not null and exists(select 1 from public.emp_messages m where m.id=message_id))
  or (space_post_id is not null and exists(select 1 from public.emp_space_posts sp where sp.id=space_post_id))
);

drop policy if exists "attach own media to own content" on public.emp_media_attachments;
create policy "attach own media to own content" on public.emp_media_attachments
for insert to authenticated with check (
  attached_by=auth.uid()
  and exists(
    select 1 from public.emp_media_assets a
    where a.id=media_id and a.owner_id=auth.uid() and a.status='ready'
  )
  and (
    (post_id is not null and exists(
      select 1 from public.emp_posts p where p.id=post_id and p.author_id=auth.uid()
    ))
    or
    (message_id is not null and exists(
      select 1 from public.emp_messages m where m.id=message_id
        and m.sender_id=auth.uid()
        and public.emp_is_conversation_member(m.conversation_id)
    ))
    or
    (space_post_id is not null and exists(
      select 1 from public.emp_space_posts sp where sp.id=space_post_id
        and sp.author_id=auth.uid()
        and public.emp_is_space_member(sp.space_id)
    ))
  )
);
drop policy if exists "authors remove their attachments" on public.emp_media_attachments;
create policy "authors remove their attachments" on public.emp_media_attachments
for delete to authenticated using (attached_by=auth.uid());

-- IMPORTANT STORAGE SETUP (not executed by this migration):
-- Create a PRIVATE Supabase Storage bucket named 'emp-media'.
-- Keep public access disabled. Enforce size/MIME limits in bucket settings and
-- repeat validation in a trusted upload-signing endpoint.
-- Object key format: <auth.uid()>/<random-uuid>/<sanitized-filename>.
-- Never accept arbitrary object paths from clients; never expose service-role keys.
-- Generate short-lived signed URLs only after checking emp_media_assets.status='ready'
-- and the requesting user's access to the linked parent record.
-- Scan/transcode media before setting status='ready'; quarantine rejected uploads.
-- The 250 MiB database ceiling is a hard metadata guard, not a recommended bucket limit.
