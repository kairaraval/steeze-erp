# Steeze OS

Steeze's internal operations system: sales, production, purchasing, logistics,
payroll and team chat, in one web app.

- **Live:** https://steeze-erp.vercel.app (every push to `main` deploys here)
- **App code:** `src/app.jsx` (single React file, compiled by esbuild)
- **Backend:** Supabase. The structure of the live database is recorded in
  [`database/`](database/README.md).

## Build locally

```sh
npm install
npm run build   # writes version.json, app.js and styles.css
```

Then serve the folder with any static server (for example `npx serve .`) and
open `index.html`.

## Making changes

Never push to `main`. Work on a branch, open a pull request, and check the
Vercel preview link. Only kaira merges. See [CLAUDE.md](CLAUDE.md) for the full
house rules, including build numbering and database rules.
