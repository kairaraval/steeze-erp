# Eezy — the Steeze OS AI helper

Phase 1 is **read-only**: staff ask plain-language questions about Steeze OS
data and can get a daily briefing. Eezy cannot create, change, approve or delete
anything.

## How it works

- The "Ask Eezy" button (bottom right of every screen except Team Chat) opens a
  chat panel in `src/app.jsx` (`EezyLauncher`).
- Questions go to the Vercel serverless function `api/eezy.js`. The Anthropic
  API key lives only there, as a Vercel environment variable.
- Every database lookup uses the signed-in person's **own** Supabase session, so
  row-level security applies exactly as in the app. `api/_lib/eezy-access.js`
  narrows it further to the areas each role sees in its sidebar (for example,
  production roles cannot ask about sales deals; non-finance roles see only their
  own budget requests). Sewing costs (subcon rates per garment and in-house
  piece rates) are only for roles that see the Subcon Sewing / In-House Sewing
  Payroll screens: admin, AGM, accounting, production, production supervisor,
  production assistant, sewing lead and purchasing admin.
- Readable tables and columns are listed in `api/_lib/eezy-catalog.json`, built
  from `database/schema.sql` by `node scripts/gen-eezy-catalog.js`. Bank details,
  files, signatures and commission settings are left out.
- Model: `claude-haiku-5-5` (override with the `EEZY_MODEL` env var).

## Settings (Vercel → Project → Settings → Environment Variables)

| Name | Value |
|---|---|
| `ANTHROPIC_API_KEY` | required — the key from console.anthropic.com |
| `EEZY_MODEL` | optional — defaults to `claude-haiku-5-5` |
| `EEZY_ENABLED` | optional — set to `off` to switch Eezy off instantly |
| `EEZY_USERS` | optional — who may use Eezy: `all`, or a comma list of profile ids. Unset = the pilot list in `api/eezy.js` (kaira + Miko, from 2026-12-02). |

## Spending guards

- **Monthly cap:** set a monthly spend limit on the API key's workspace in the
  Anthropic Console (Settings → Limits). When it is reached Eezy replies that the
  monthly limit is reached, and nothing more is charged.
- Per question: at most 6 database lookups, 12 earlier messages of history, and
  a capped size for each lookup result.
- Per person: about 40 questions an hour.
