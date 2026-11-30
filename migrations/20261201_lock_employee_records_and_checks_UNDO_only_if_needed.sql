-- UNDO for 20261201_lock_employee_records_and_checks.sql. Run only if something breaks.
begin;
drop policy if exists employees_hr_finance_all on public.employees;
drop policy if exists employees_own_read on public.employees;
create policy employees_all_authed on public.employees for all to public
  using (((select auth.uid()) is not null)) with check (((select auth.uid()) is not null));
drop policy if exists checks_finance_all on public.checks;
create policy staff_only_lockout on public.checks for all to public
  using ((select is_staff())) with check ((select is_staff()));
drop policy if exists check_booklets_finance_all on public.check_booklets;
create policy staff_only_lockout on public.check_booklets for all to public
  using ((select is_staff())) with check ((select is_staff()));
-- employees_directory and is_finance_staff() can stay; they are harmless.
commit;
