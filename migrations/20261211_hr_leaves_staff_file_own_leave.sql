-- db-fixes/22 — let staff file their OWN leave (pending only), and let their
-- APPLIED live 2026-12-11 with kaira's OK (Supabase SQL editor).
-- assigned approvers act on it. Mirrors the attendance_filings policies.
-- Before: only admin / hr / hr_admin / agm could insert into hr_leaves, so
-- "File Leave" from My Profile failed for everyone else with
-- "new row violates row-level security policy for table hr_leaves".
-- Nothing else changes: HR/Admin/AGM keep full access; reading is unchanged.
begin;

-- 1) An employee can file a leave for themself, and only as 'pending'.
drop policy if exists hr_leaves_own_insert on public.hr_leaves;
create policy hr_leaves_own_insert on public.hr_leaves
  as permissive for insert to authenticated
  with check (
    employee_id in (select public.my_employee_ids())
    and coalesce(status,'pending') = 'pending'
  );

-- 2) An employee can edit / withdraw their own leave while it is still pending
--    (cannot approve it: the row must stay 'pending').
drop policy if exists hr_leaves_own_pending on public.hr_leaves;
create policy hr_leaves_own_pending on public.hr_leaves
  as permissive for update to authenticated
  using (
    employee_id in (select public.my_employee_ids())
    and coalesce(status,'pending') = 'pending'
  )
  with check (
    employee_id in (select public.my_employee_ids())
    and coalesce(status,'pending') = 'pending'
  );

-- 3) The employee's Approver 1 / Approver 2 (set on the employee record) can
--    approve / reject that employee's leave. No delete.
drop policy if exists hr_leaves_approver_update on public.hr_leaves;
create policy hr_leaves_approver_update on public.hr_leaves
  as permissive for update to authenticated
  using (public.is_approver_of(employee_id))
  with check (public.is_approver_of(employee_id));

commit;
