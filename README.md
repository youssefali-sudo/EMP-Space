[object Object]

## EMP Premium Max, Vault and Apples Market

- The official eight-item EMP collectible catalog is defined in the application and in the SQL migration draft.
- Vault includes series filters and collectible detail views.
- Premium Max benefits and entitlement rules are documented.
- `supabase/migrations/0001_emp_vault_market.sql` is a database migration draft containing RLS policies and trusted marketplace RPCs. It has **not** been applied to Supabase.
- No real membership activation, collectible ownership, wallet balance, Apples issuance, listing or purchase is live until the migration is reviewed, applied, tested, and connected to authenticated server-side actions.


## EMP Social and Messaging schema

- `supabase/migrations/0002_emp_social_messaging.sql` drafts the core schema for profiles, follow relationships, posts, reactions, bookmarks, blocks, reports, direct conversations, and messages.
- Row-level security and a trusted direct-conversation RPC are included in the draft.
- This SQL has not been applied to Supabase, and the current UI is not connected to it. Realtime, storage, push notifications, channels, group administration and E2EE remain unimplemented.


## EMP Groups and Channels schema

- `supabase/migrations/0003_emp_groups_channels.sql` adds groups, channels, memberships, member-only posts, hashed invites, reports and trusted membership RPCs.
- The migration is a source draft only and has not been run or connected to the prototype UI.


## EMP Media and Attachments schema

- `supabase/migrations/0004_emp_media_storage.sql` drafts private media metadata and attachment links for posts, messages, and group/channel posts.
- The intended bucket is private (`emp-media`). Bucket provisioning, MIME/size settings, signed upload/download endpoints, scanning/transcoding, and client upload UI are separate tasks.
- The migration has **not** been applied or tested against Supabase. No real media upload or sharing is live.
