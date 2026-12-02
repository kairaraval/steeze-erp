-- DB fix 13 — Other Collections: let the Accounting Officer save collections
-- Problem: "new row violates row-level security policy for table other_collections".
-- The app shows the "New collection" button to admin, accounting AND
-- accounting_officer, but the database only allowed admin and accounting to
-- write. This adds accounting_officer to the write rule. Reading is unchanged
-- (all staff can still view).
-- Applied to live 2026-12-02 with kaira's approval (via SQL editor).

begin;
drop policy if exists oc_write on public.other_collections;
create policy oc_write on public.other_collections
  as permissive
  for all
  to authenticated
  using ((select is_admin()) or (select is_accounting()) or (select is_accounting_officer()))
  with check ((select is_admin()) or (select is_accounting()) or (select is_accounting_officer()));
commit;

-- Check: should list oc_write with is_accounting_officer() in it
select policyname, cmd, qual, with_check from pg_policies where tablename = 'other_collections';
