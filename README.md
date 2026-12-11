# EMP Space

**EMP Space** is the social and messaging foundation of the EMP ecosystem.

## Phase 1 — Foundation

- Next.js App Router + TypeScript
- Arabic-first RTL layout
- Dark responsive design system
- Social home shell with stories, feed preview, profile sidebar, wallet preview, and navigation
- Drawer navigation and basic local UI interactions

> This phase uses clearly labeled demo content. Authentication, database persistence, messaging, payments, and end-to-end encryption are not implemented yet.

## Getting started

```bash
npm install
npm run dev
```

## Phase 2 — Local identity prototype

- Editable display name, username, bio, and account accent color
- Profile page with profile statistics and content tabs
- Local profile persistence in the browser
- Username format validation (3–24 lowercase letters, numbers, or underscores)
- Profile navigation from the account card and side drawer

> Usernames are not globally unique yet. Availability checks, account ownership, avatars, and synced profiles require the authentication/database phase. Profile data is currently stored only in this browser.

## Current development notes

- Feed posts and profile preferences use local browser storage for prototyping.
- Chats, channel subscriptions, EMP AI, wallet balances, and real media uploads remain demo interfaces.
- No Supabase project, environment variables, or Vercel deployment is configured yet.

## Phase 3 — Feed interaction prototype

- Create posts and persist them in browser storage
- Like and save posts locally
- Add local comments to feed posts
- Copy post text for sharing
- Search posts by author, handle, and content

> Feed interactions are local prototypes and do not sync between users. Media upload, server-side reactions, moderation, and real-time updates are still pending.

## Full product scope

See [PRODUCT_ROADMAP.md](./PRODUCT_ROADMAP.md) for the Telegram-style messaging/community capabilities, X-style social capabilities, original EMP features, platform foundations, and staged delivery plan. This roadmap describes the target product; it does not imply that unimplemented services are already live.

## Planned phases

1. Foundation and responsive UI
2. Identity, authentication, profiles, and unique usernames
3. Feed, posts, comments, reactions, and media
4. Chats, realtime presence, and secure messaging architecture
5. Channels, bots, and discovery
6. EMP AI integration
7. Wallet, apples, tokens, and Premium entitlements
8. Security review, accessibility, tests, and release readiness

## Deployment policy

No Vercel project or deployment is configured during development. Deployment is intentionally postponed until the final release review.
