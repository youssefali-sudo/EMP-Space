# EMP Space — Product Feature Blueprint

EMP Space is an original communications and social platform combining the broad capability areas people expect from Telegram-style messengers and X-style public social networks. This is a product scope document, not a claim that every feature is already implemented. Features are delivered in stages and must be tested before release.

## Product principles

- Original EMP identity, interface, terminology, and interaction design; do not copy another product's branding or proprietary assets.
- Arabic RTL and English LTR, responsive web and installable app experience.
- Privacy and safety by design: clear reporting, blocking, moderation, account controls, and secure defaults.
- Honest feature states: prototype, server-backed, verified, or unavailable.
- No fake encryption, fake verification, fake balances, fake delivery receipts, or fake online status.

## A. Messaging and communities (Telegram-style capability scope)

### Accounts and identity
- Sign-up/sign-in, email or phone verification, recovery, sessions, active-device list, logout other sessions.
- Unique usernames, display names, profile photos, bio, profile links, accent themes, public/private profiles.
- Contacts, contact discovery with explicit permission, QR/profile links, invite links.
- Privacy controls for last seen, online status, profile photo, calls, groups, forwarding, and who can add the user.

### One-to-one chats
- Text, replies, forwards, edits, deletes, reactions, pins, saved messages, drafts, scheduled messages.
- Read/delivery states only when supported by server state and user privacy preferences.
- Typing/presence indicators with privacy controls.
- Attachments: images, video, documents, audio, voice notes, location sharing, contacts, stickers, GIFs.
- Upload progress, retry, compression, previews, captions, file-size/type validation.
- Search within chat, date navigation, media/file/link shared tabs, chat folders, archive, mute, pin, unread markers.
- Multi-device sync and message history with clear retention rules.

### Groups and supergroups
- Create groups, invite links, join requests, member roles and granular permissions.
- Owners/admins/moderators, restricted members, slow mode, approval mode, anti-spam controls.
- Topics/threads, replies, mentions, pinned messages, polls, quizzes, shared files.
- Member list, admin log, moderation actions, report/ban/mute controls.
- Group voice/video rooms only after secure media infrastructure is designed and reviewed.

### Channels and broadcasting
- Public/private channels, usernames, invite links, join requests, subscriber counts.
- Admin roles, scheduled posts, drafts, pinned posts, comments/discussion group.
- Reactions, polls, media albums, view analytics, forward attribution settings.
- Channel discovery, categories, recommendations, notifications and mute controls.

### Bots and automation
- Bot profiles, commands, menus, permissions, deep links, inline interactions.
- Bot creation/management through an EMP Bot Studio (our original BotFather-like workflow).
- Webhook/API tokens stored securely, rate limits, abuse controls, scopes and revocation.
- Bot directory and verified publisher process.

### Calls and live communication
- Voice/video calls, group calls, screen sharing, noise controls, call history and permissions.
- Requires a dedicated WebRTC/SFU infrastructure, TURN relay planning, abuse reporting, and device testing; not simulated in the UI.

### Personal productivity and premium
- Saved Messages / personal cloud space, chat folders, tags, reminders, drafts, scheduled send.
- Premium subscriptions, larger limits, profile customization, exclusive reactions/stickers and advanced tools.
- Stars-like creator support and digital gifts only after a compliant, auditable wallet and payment design.
- Clear receipts, refund/support flow, transaction history, fraud prevention and age-appropriate restrictions.

## B. Public social network (X-style capability scope)

### Feed and publishing
- For You / Following / Latest feeds with transparent ranking controls.
- Short posts, long-form posts, threads, drafts, edit window/version history, scheduled publishing.
- Text formatting, links, hashtags, mentions, polls, images, video, GIFs and accessible alt text.
- Media galleries, video captions, playback controls and upload retry.
- Quote posts, reposts, bookmarks, likes and reaction sets.
- Content warnings and audience selection; public, followers, private/community scopes.
- Read-more expansion for long posts and permalink/share cards.

### Social graph and discovery
- Follow/unfollow, followers/following lists, follow requests for protected accounts.
- Lists, custom feeds, topic follows, trends, search, people discovery, suggested accounts.
- Hashtag/topic pages, advanced search filters and saved searches.
- Profile tabs for posts, replies, media, likes (privacy-controlled), highlights and pinned post.

### Conversation and creator tools
- Replies, nested threads, mentions, quote-post discussions, reply controls.
- Mute, block, restrict, hide replies, keyword filters, report and appeal.
- Creator analytics: impressions, engagement, audience growth and post performance.
- Verified identity process with clear criteria; no decorative fake verification.
- Community spaces with moderators, rules, membership and reporting.

### Trust, safety and integrity
- Spam/bot detection, rate limits, link safety, impersonation reporting.
- User controls for sensitive media, unwanted interactions, mentions and notifications.
- Moderation queues, evidence preservation, appeals and transparent enforcement logs.
- Accessibility: keyboard navigation, screen-reader labels, contrast, captions and reduced motion.

## C. Original EMP features
- EMP AI: explain/summarize public posts, translate, draft, search personal content with explicit consent.
- EMP Space identity shared across EMP products, with scoped permissions and account controls.
- Apples / Tokens / Gifts as a transparent, auditable reward layer (not enabled until ledger and compliance review).
- EMP Vault for user-owned collectibles and saved content, with export and deletion controls.
- EMP Bot Studio for building and managing bots.
- EMP Spaces: topic communities that combine channel broadcasts, group discussions, events and resources.
- Custom profile accents, creator pages, channel themes and accessibility-first personalization.

## D. Platform foundations (required before production)
- Authentication, globally unique usernames, account recovery and secure sessions.
- Database schema, migrations, row-level security, server-side authorization and audit logs.
- Realtime delivery, offline queue, idempotency, retry, push notifications and multi-device sync.
- Object storage, signed uploads/downloads, media processing, CDN, quotas and abuse scanning.
- Search indexing, feed ranking, analytics privacy and observability.
- End-to-end encryption design for eligible private chats, including key lifecycle, device linking, safety numbers, forward secrecy and recovery trade-offs. Never label chats E2EE until independently reviewed and verified.
- Backups, export/delete workflows, retention controls, incident response and disaster recovery.
- Security testing, accessibility testing, performance testing, load testing and release checklist.

## E. Delivery sequence

| Stage | Scope | Exit condition |
|---|---|---|
| 1 | Responsive foundation, themes, navigation | Core pages work across mobile and desktop |
| 2 | Profiles and identity prototype | Profile editing and validation verified |
| 3 | Feed interactions | Posts, likes, comments, bookmarks persist locally and tests pass |
| 4 | Messaging UI and data model | Chat list, conversation UI, drafts, reply/forward states and schema reviewed |
| 5 | Groups and channels | Membership, roles, permissions and channel publishing designed |
| 6 | Social graph and discovery | Follow graph, search, lists, trends and feed controls implemented |
| 7 | Media pipeline | Secure upload, processing, previews and limits verified |
| 8 | Realtime and notifications | Delivery, presence, sync, offline and push tested |
| 9 | Bots, calls and live features | Bot permissions and WebRTC infrastructure reviewed |
| 10 | EMP AI, Premium, wallet and Vault | Consent, billing, ledger and abuse controls reviewed |
| 11 | Security, accessibility and release | Independent security review, tests and deployment readiness complete |

## Current implementation status

- Implemented prototypes: responsive shell, theme switch, local profile editor, local feed composer, local likes, comments, bookmarks and post-text copy.
- Not yet implemented as real services: account authentication, globally unique usernames, server sync, real chats, groups, channel publishing, media uploads, calls, bots, notifications, E2EE, Premium billing, wallet ledger, AI backend and moderation services.
- Current local prototype data lives in the browser and does not sync between users or devices.
- Vercel and Supabase remain intentionally unconfigured until the final integration stage.

## Latest prototype progress

- Messaging prototype now includes conversation search, reply, edit/delete for local outgoing messages, and local pinned-message state.
- Groups prototype includes local group creation, sample membership roles, and a groups navigation screen.
- Channels prototype includes local channel creation, follow/unfollow controls, a channel switcher, and local channel-post publishing.
- These features persist in this browser only. Membership, roles, follower counts, publishing, notifications, and message delivery are not server-authoritative until backend integration.

## Social network prototype progress

- Added an Explore page with local hashtag discovery, topic cards, community search, and suggested accounts. Selecting a topic opens the latest feed with that search term.
- Trending topics are calculated from locally saved post text only; this is not a global trend service until backend indexing is connected.


- Feed modes: For You, Following, and Latest.
- Local follow/unfollow controls for suggested accounts.
- Local repost tracking and quote-post composer shortcut.
- Follow state and repost state are saved in browser storage.
- These controls are prototypes; follow graphs, feed ranking, repost reach, and quote publishing need server-side accounts and database integration.

## EMP Premium Max product progress

- Added an EMP Premium hub with original EMP-branded profile color gradients and selectable emoji status, persisted in local browser profile settings.
- Added a Premium feature roadmap covering account badge, exclusive reactions/stickers, voice transcription, translation, larger uploads, animated profile options, and advanced controls.
- Premium Max is the planned top membership tier. Membership entitlement and feature access must be verified server-side; browser state must never grant paid access.

## Multi-platform delivery targets

The product is being prepared as one shared application experience with platform-specific packaging:

1. **Web / PWA:** Next.js web app, installable manifest, app icon, standalone display metadata.
2. **Android APK:** package the web experience with Capacitor after authentication, routing, media permissions, deep links, and push-notification behavior are ready. Build and sign release APK/AAB using Android tooling/CI.
3. **Windows:** package a desktop build with Tauri 2 (preferred lightweight desktop shell) and produce signed installer artifacts such as MSI/EXE.
4. **macOS:** package the same desktop experience with Tauri 2 and produce a signed/notarized DMG; macOS signing requires Apple developer credentials.
5. **Shared services:** one backend/API, account identity, synchronized data, secure session handling, and platform-aware notifications. Do not use separate local-only data stores as the production source of truth.

### Packaging readiness rules

- Keep platform-specific code behind small adapters (push, file picker, share sheet, deep links, secure storage).
- Use responsive layouts and touch-friendly controls across phone, tablet, and desktop.
- Add install/update version checks and release notes before distributing native builds.
- Test account sign-in, session refresh, file upload/download, notifications, deep links, and logout on each platform.
- Never claim an APK, Windows installer, or macOS DMG exists until an actual build artifact has been generated, tested, and signed as required.

### Current packaging status

- PWA manifest and original SVG app icon have been added.
- This makes the web app install metadata available; it does **not** mean native APK/EXE/DMG files have been built.
- Capacitor and Tauri wrappers, native permissions, signing, store distribution, and automatic native-app updates remain future tasks.


## EMP Premium Max, Vault, and Apples Market

This is the intended product model, not a browser-side simulation.

### Membership
- Product tier: `premium_max`.
- The server-side membership entitlement determines whether an account has Premium Max.
- Premium Max includes access to the complete official EMP collectible catalog.
- Never grant the entitlement from client-side state or local storage.

### Collectibles
- Maintain an official catalog with stable collectible IDs, series, rarity, artwork, descriptions, and release status.
- Premium Max ownership is represented by server-side ownership records for every included collectible.
- The Vault reads ownership and collectible metadata from the database.
- A collectible can be listed only when the seller has an active ownership record and the item is not already listed or otherwise locked.

### Apples wallet and market
- Apples is the in-platform unit used for collectible marketplace purchases and sales.
- Wallet balances are stored server-side as integer units; no client-side balance is authoritative.
- Each listing records collectible ownership, seller, asking price in Apples, status, and timestamps.
- A purchase must execute as one database transaction: lock the listing and relevant wallet rows, verify listing availability and buyer balance, debit the buyer, credit the seller, transfer ownership, close the listing, and append immutable ledger entries.
- Add idempotency keys, database constraints, and server-side authorization to prevent duplicate purchases, overselling, negative balances, and forged ownership.
- The client must never directly update wallet balances, ownership, or marketplace status.

### Planned Supabase tables
- `emp_memberships`: user, tier, status, start/end timestamps, entitlement source.
- `emp_collectible_catalog`: stable item key, title, series, rarity, artwork path, metadata, release state.
- `emp_collectible_ownership`: user, collectible, acquisition source, acquired timestamp, optional unique ownership instance.
- `emp_wallets`: user and Apples balance.
- `emp_wallet_ledger`: append-only credit/debit records, reference type/id, idempotency key, created timestamp.
- `emp_market_listings`: collectible ownership, seller, asking Apples, listing status, timestamps.
- `emp_market_transactions`: listing, buyer, seller, price, status, unique idempotency key, completion timestamp.

### Current implementation boundary
- The web app now defines the Premium Max, Vault, and Market product surfaces and the official collectible catalog.
- No membership entitlement, wallet balance, ownership, listing, or purchase is fabricated in the browser.
- Marketplace writes remain unavailable until the Supabase schema, RLS policies, and trusted transaction RPC/server action are implemented and tested.


### Premium Max product rules

- Premium Max is a named membership tier, not a cosmetic profile toggle.
- A valid server-side entitlement unlocks the complete EMP Vault catalog and the marketplace seller capability.
- Catalog membership and individual ownership are distinct concepts: membership grants the included collection according to the published issuance policy; ownership rows track each collectible instance and its current holder.
- A marketplace sale transfers the existing ownership instance. It never duplicates a collectible.
- Apples is an internal platform unit. Its issuance, top-up, redemption, transfer limits, and any cash conversion are separate policy decisions and must not be implied by the UI.
- Membership price, duration, renewal, cancellation, refund handling, marketplace fee, and collectible retention after expiry must be decided and disclosed before subscriptions or trading are enabled.
- The client UI must display membership and balances from authenticated server responses only.


### EMP Vault / Apples implementation blueprint

- Migration draft: `supabase/migrations/0001_emp_vault_market.sql`.
- The migration defines the official catalog, Premium Max membership records, one-time per-account collectible entitlements, current ownership, Apples wallets, append-only ledger records, market listings, transactions, and transfer history.
- Trusted RPCs: `emp_claim_premium_collection`, `emp_create_market_listing`, `emp_cancel_market_listing`, and `emp_buy_market_listing`.
- Marketplace purchase is one database transaction: lock listing and wallet rows, validate ownership and balance, move Apples, transfer the existing collectible, append ledger and transfer records, and close the listing.
- A permanent entitlement record prevents a former owner from re-minting a collectible after selling it.
- The migration is committed as source code only. It has NOT been run against any Supabase project. Review it, test it in a disposable project, and decide the Apples issuance policy before production use.
- Membership billing/activation is intentionally not included. Only a trusted admin/payment-verification process may create active membership rows.


### EMP social and messaging schema draft

- Migration draft: `supabase/migrations/0002_emp_social_messaging.sql`.
- Core entities: profiles, follow requests/relationships, posts and replies/quotes, reactions, bookmarks, blocks, reports, conversations, conversation members, and messages with attachment metadata.
- RLS is enabled with owner/member checks and block-aware profile/post visibility.
- Direct conversations are opened through `emp_start_direct_conversation`; the RPC checks blocks and serializes creation to avoid duplicate direct threads.
- Conversation membership writes are intentionally restricted to trusted workflows; messages require the authenticated sender to be a member.
- This migration does not implement channels, group administration, storage upload policies, realtime delivery, push notifications, message search, or end-to-end encryption.
- It has not been applied or run against Supabase. Review and test policies with multiple test accounts before connecting the UI.


### EMP Groups and Channels schema draft

- Migration draft: `supabase/migrations/0003_emp_groups_channels.sql`.
- Adds public/private groups and channels, membership roles, member-only posts, hashed invite tokens, reports, and join/leave/invite RPCs.
- Invite tokens are generated server-side, stored only as SHA-256 hashes, may expire, and can have a maximum-use limit.
- Membership changes are performed through trusted RPCs rather than direct client writes.
- Channel/group content is readable only by active members in this draft; public discovery exposes public space metadata.
- This schema is not yet connected to the existing browser-only groups/channels UI and has not been applied to Supabase.


### EMP media and attachments schema draft

- Migration draft: `supabase/migrations/0004_emp_media_storage.sql`.
- Adds media asset metadata (owner, private bucket key, MIME type, byte size, checksum, dimensions/duration, processing status) and attachment links to posts, messages, and group/channel posts.
- RLS restricts metadata registration to the authenticated owner and attachment creation to the owner of the media and the parent content. Read access follows the parent content's RLS visibility.
- Client users cannot mark uploads ready or change/delete asset metadata; trusted server-side processing must validate, scan, and update media status.
- Storage is intentionally private. Create the `emp-media` bucket separately, configure MIME/size limits, and issue short-lived signed URLs only after authorization checks. This migration does not create a bucket or upload endpoint.
- This is a source draft only. It has not been applied or tested against Supabase. Browser upload UI and media processing are not connected yet.


## Native app packaging progress

- The master EMP app icon at `public/emp-icon.svg` has been refreshed with an original EMP monogram/orbit mark.
- Next.js is configured for static export so one web build can be shared by mobile and desktop shells.
- Capacitor configuration and scripts are in place for Android packaging.
- Tauri 2 desktop configuration and Rust entry points are in place for Windows/macOS packaging.
- `.github/workflows/app-builds.yml` defines CI jobs for Android debug APK, Windows installers, and an unsigned macOS DMG.
- `APP_PACKAGING.md` documents build commands and release limitations.
- These are packaging sources and CI definitions, not proof that binaries have successfully built. Inspect successful workflow artifacts and test on actual devices before calling the apps ready.
- Android push notifications, deep links, media permissions, offline sync, and signed store release remain future work. macOS signing/notarization is not configured.
