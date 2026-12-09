# Database structure (baseline)

This folder is a written record of how the live Supabase database is built.
It was copied from the live database on **30 Nov 2026** (after Build 1047).
Updated afterwards for the database fixes in `migrations/20261130_*.sql`, `migrations/20261201_*.sql` `migrations/20261202_*.sql`, `migrations/20261203_*.sql`, `migrations/20261205_*.sql`, `migrations/20261206_*.sql` and `migrations/20261209_marketing_studio_phase1.sql` (the 20261205 one, 20261206_import_shipments and 20261209_marketing_studio_phase1 are appended at the end of `schema.sql`).

Nothing in this folder runs by itself. The app does not read it, Vercel does not
use it, and it does not change the live database. It is a reference so that
future changes can be compared against a known starting point.

## What's here

| File | What it is |
| --- | --- |
| `schema.sql` | The full structure: every table and column, keys and links between tables, indexes, database functions, views, triggers, row level security (who can see and edit what), storage buckets and their access rules, and which tables send live updates. |
| `migration_history.txt` | The list of 309 changes that have already been applied to the live database, oldest first, by version and name. |

Snapshot totals: 205 tables, 3 views, 54 functions, 34 triggers, 515 constraints,
488 indexes, 443 table access rules (RLS policies), 3 storage buckets with
12 storage access rules, 10 tables on live updates (realtime).

## What's not here

- **No data.** No customers, orders, employees, or any other rows.
- **No users or passwords.** Supabase's own login tables (the `auth` schema) are
  managed by Supabase and are left out, except for the one trigger that creates a
  staff profile when someone signs up.
- **No secrets.** The two push-notification triggers call an edge function with
  the project's publishable key. That key is replaced with
  `<SUPABASE_PUBLISHABLE_KEY>` in this file.
- Supabase's built-in schemas (`auth`, `storage`, `realtime`, `vault`, and so on)
  are not copied; only our own rules on top of them are.

## How it was checked

`schema.sql` was loaded into a blank, throwaway Postgres database (with small
stand-ins for Supabase's built-in pieces). It loaded with no errors, and the
counts of tables, constraints, indexes, functions, triggers, and
policies matched the live database exactly.

## Rules for using it

- **Never run `schema.sql` against the live database.** It is a snapshot, not a
  change.
- This is not in `supabase/migrations/` on purpose. If it were, Supabase tools
  could mistake it for a new change and try to apply it to the live database.
- When the database changes, add the change as its own file (for example in
  `migrations/`, like `company_goals.sql`) and refresh this snapshot so the two
  stay in step.
