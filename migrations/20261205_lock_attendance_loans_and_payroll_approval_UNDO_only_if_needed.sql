-- UNDO for 17: puts back the old "any staff" rules and removes the payroll-run guard.
begin;
drop trigger if exists trg_payroll_run_status_guard on public.payroll_runs;
drop function if exists public.payroll_run_status_guard();

drop policy if exists dtr_days_read on public.dtr_days;
drop policy if exists dtr_days_write on public.dtr_days;
create policy dtr_days_staff_lockout on public.dtr_days for all to public
  using ((select public.is_staff())) with check ((select public.is_staff()));

drop policy if exists attendance_filings_read on public.attendance_filings;
drop policy if exists attendance_filings_manage on public.attendance_filings;
drop policy if exists attendance_filings_own_insert on public.attendance_filings;
drop policy if exists attendance_filings_own_pending on public.attendance_filings;
create policy attendance_filings_staff_lockout on public.attendance_filings for all to public
  using ((select public.is_staff())) with check ((select public.is_staff()));

drop policy if exists attendance_punches_attendance_staff on public.attendance_punches;
create policy attendance_punches_staff_lockout on public.attendance_punches for all to public
  using ((select public.is_staff())) with check ((select public.is_staff()));

drop policy if exists employee_loans_payroll_staff on public.employee_loans;
drop policy if exists employee_loans_own_read on public.employee_loans;
create policy emp_loans_all_authed on public.employee_loans for all to public
  using (((select auth.uid()) is not null)) with check (((select auth.uid()) is not null));
drop policy if exists employee_loan_inst_payroll_staff on public.employee_loan_installments;
drop policy if exists employee_loan_inst_own_read on public.employee_loan_installments;
create policy emp_loan_inst_all_authed on public.employee_loan_installments for all to public
  using (((select auth.uid()) is not null)) with check (((select auth.uid()) is not null));

drop function if exists public.is_approver_of(uuid);
drop function if exists public.is_attendance_staff();
commit;
