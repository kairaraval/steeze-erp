# Steeze OS — house rules

Steeze OS is Steeze's internal operations system (sales, production, purchasing,
logistics, payroll, chat). It is owned by **kaira**. Read this before changing
anything.

## How the app is built

- The whole app is one file: `src/app.jsx` (~60k lines of React). There is no
  bundler and no npm runtime dependencies.
- `npm run build` (run by Vercel on every deploy) does three things:
  1. `gen-version.js` reads the build number from `src/app.jsx` and writes
     `version.json`.
  2. esbuild compiles `src/app.jsx` to `app.js`.
  3. Tailwind compiles `src/input.css` to `styles.css`.
  `app.js`, `styles.css` are build output and are git-ignored.
- `index.html` loads React, ReactDOM and Supabase from public CDNs (unpkg and
  jsDelivr), with a fallback CDN for each. **These URLs are pinned to exact
  versions** (React 18.3.1, ReactDOM 18.3.1, supabase-js 2.119.2). Never use a
  floating version like `react@18` or `supabase-js@2`: an upstream release would
  then change the live app with no deploy. Upgrading a library is a deliberate
  change in its own PR, tested on the Vercel preview. Keep the primary URL, the
  `preload` hint and the fallback in `index.html` on the same version.
- `sw.js` is the service worker (offline app shell + OneSignal push). Bump
  `CACHE_NAME` in it when the cached shell must be forced to refresh.

## Build numbering

- Line 13 of `src/app.jsx` holds `const BUILD = "Live build NNNN · <what changed> · Build NNNN-1 · …"`.
  The newest build goes first; older notes stay after it.
- Every release that changes the app bumps the number by one and adds a short,
  plain-language note of what changed. The app compares this number with
  `version.json` to show the "New version available" pill.
- Commits are named `Build NNNN — short description`
  (for example `Build 1047 — Freeze Flow board header + project column`).
  Repo-only changes that don't touch the app (docs, database snapshot, config)
  use a plain descriptive name without a build number.

## How deploys work

- The repo is `kairaraval/steeze-erp` on GitHub, deployed by Vercel.
- **Every push to `main` deploys live to https://steeze-erp.vercel.app** for the
  whole team.
- Every other branch gets its own Vercel preview link, which is where changes
  are checked before going live.

## Rules

1. **Never push to `main`.** Put every change on a new branch and open a pull
   request so Vercel builds a preview link.
2. **Only kaira merges** pull requests.
3. Run `npm run build` before opening a PR and make sure it succeeds.
4. Explain each PR in plain language for a non-engineer: what changes for the
   people using the app, and how to check it on the preview.
5. **Never change the live Supabase database without kaira's explicit
   approval.** That means no migrations, no schema changes, and no writes or
   deletes of data. Reading to investigate is fine.

## Database

- The backend is Supabase (Postgres + auth + storage + realtime). The app talks
  to it directly from the browser with the publishable key.
- `database/` holds the **baseline snapshot** of the live database structure
  (`schema.sql`) and the list of migrations already applied
  (`migration_history.txt`). See `database/README.md`. Never run `schema.sql`
  against the live database; it is a reference, not a change.
- New database changes go in their own SQL file in `migrations/` (like
  `migrations/company_goals.sql`), are applied only after kaira approves, and
  the snapshot in `database/` is refreshed afterwards so the two stay in step.

## Other folders

- `docs/` — planning notes and playbooks.
- `training-assets/` — staff training modules (standalone HTML).
- `payroll-test-seed-nov2026.sql` — test data for payroll; only for test use,
  never against live data without approval.
