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

## Phase 2 — Local identity prototype\n\n- Editable display name, username, bio, and account accent color\n- Profile page with profile statistics and content tabs\n- Local profile persistence in the browser\n- Username format validation (3–24 lowercase letters, numbers, or underscores)\n- Profile navigation from the account card and side drawer\n\n> Usernames are not globally unique yet. Availability checks, account ownership, avatars, and synced profiles require the authentication/database phase. Profile data is currently stored only in this browser.\n\n## Current development notes\n\n- Feed posts and profile preferences use local browser storage for prototyping.\n- Chats, channel subscriptions, EMP AI, wallet balances, and real media uploads remain demo interfaces.\n- No Supabase project, environment variables, or Vercel deployment is configured yet.\n\n## Planned phases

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
