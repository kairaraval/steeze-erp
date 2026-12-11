-- UNDO db-fixes/22 — back to HR/Admin/AGM-only leave filing.
begin;
drop policy if exists hr_leaves_own_insert on public.hr_leaves;
drop policy if exists hr_leaves_own_pending on public.hr_leaves;
drop policy if exists hr_leaves_approver_update on public.hr_leaves;
commit;
