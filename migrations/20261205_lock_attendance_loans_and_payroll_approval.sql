-- 17 · Payroll launch: lock attendance, company loans and payroll approval.
-- kaira approved 2026-12-05. Undo: 17_UNDO_only_if_needed.sql
--
-- Problem: dtr_days, attendance_filings, attendance_punches, employee_loans and
-- employee_loan_installments let ANY staff account read and change every row
-- (rule: "is staff"). Someone could approve their own attendance, add OT hours,
-- or mark a loan paid straight through the database. Also any payroll role
-- (incl. HR, the preparer) could set a payroll run to 'approved' directly.
--
-- After this:
--  • Attendance (dtr_days, attendance_filings): payroll roles (admin, agm, accounting,
--    accounting_officer, hr, hr_admin) + production_supervisor manage all rows; an
--    employee's Approver 1 / 2 can read and update that employee's rows; every
--    employee reads their own and can file their own (filings) while pending.
--  • Biometric punches: payroll roles + production_supervisor only (the
--    biometric-ingest function uses the service key, so it is unaffected).
--  • Company loans + installments: payroll roles only; employees read their own.
--  • payroll_runs: only admin / AGM can move a run to 'approved'; only admin /
--    accounting / accounting_officer can mark it 'reviewed'; the status and totals
--    of an approved run can only be changed by admin / AGM.

begin;

create or replace function public.is_attendance_staff()
 returns boolean language sql stable security definer set search_path to 'public' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and deleted_at is null
                 and role in ('admin','agm','accounting','accounting_officer','hr','hr_admin','production_supervisor'))
$$;
create or replace function public.is_approver_of(emp uuid)
 returns boolean language sql stable security definer set search_path to 'public' as $$
  select exists (select 1 from public.employees e where e.id = emp
                 and (e.approver_1_id = auth.uid() or e.approver_2_id = auth.uid()))
$$;
revoke execute on function public.is_attendance_staff() from public, anon;
revoke execute on function public.is_approver_of(uuid) from public, anon;
grant execute on function public.is_attendance_staff() to authenticated;
grant execute on function public.is_approver_of(uuid) to authenticated;

-- dtr_days
drop policy if exists dtr_days_staff_lockout on public.dtr_days;
create policy dtr_days_read on public.dtr_days for select to authenticated
  using ((select public.is_attendance_staff()) or employee_id in (select public.my_employee_ids()) or public.is_approver_of(employee_id));
create policy dtr_days_write on public.dtr_days for all to authenticated
  using ((select public.is_attendance_staff()) or public.is_approver_of(employee_id))
  with check ((select public.is_attendance_staff()) or public.is_approver_of(employee_id));

-- attendance_filings
drop policy if exists attendance_filings_staff_lockout on public.attendance_filings;
create policy attendance_filings_read on public.attendance_filings for select to authenticated
  using ((select public.is_attendance_staff()) or employee_id in (select public.my_employee_ids()) or public.is_approver_of(employee_id));
create policy attendance_filings_manage on public.attendance_filings for all to authenticated
  using ((select public.is_attendance_staff()) or public.is_approver_of(employee_id))
  with check ((select public.is_attendance_staff()) or public.is_approver_of(employee_id));
create policy attendance_filings_own_insert on public.attendance_filings for insert to authenticated
  with check (employee_id in (select public.my_employee_ids()) and coalesce(status,'pending') = 'pending');
create policy attendance_filings_own_pending on public.attendance_filings for update to authenticated
  using (employee_id in (select public.my_employee_ids()) and coalesce(status,'pending') = 'pending')
  with check (employee_id in (select public.my_employee_ids()) and coalesce(status,'pending') = 'pending');

-- attendance_punches
drop policy if exists attendance_punches_staff_lockout on public.attendance_punches;
create policy attendance_punches_attendance_staff on public.attendance_punches for all to authenticated
  using ((select public.is_attendance_staff())) with check ((select public.is_attendance_staff()));

-- employee_loans + installments
drop policy if exists emp_loans_all_authed on public.employee_loans;
create policy employee_loans_payroll_staff on public.employee_loans for all to authenticated
  using ((select public.is_payroll_staff())) with check ((select public.is_payroll_staff()));
create policy employee_loans_own_read on public.employee_loans for select to authenticated
  using (employee_id in (select public.my_employee_ids()));
drop policy if exists emp_loan_inst_all_authed on public.employee_loan_installments;
create policy employee_loan_inst_payroll_staff on public.employee_loan_installments for all to authenticated
  using ((select public.is_payroll_staff())) with check ((select public.is_payroll_staff()));
create policy employee_loan_inst_own_read on public.employee_loan_installments for select to authenticated
  using (exists (select 1 from public.employee_loans l where l.id = employee_loan_installments.loan_id
                 and l.employee_id in (select public.my_employee_ids())));

-- payroll_runs: who may review / approve
create or replace function public.payroll_run_status_guard()
 returns trigger language plpgsql security definer set search_path to 'public' as $$
declare r text;
begin
  select coalesce(role,'') into r from public.profiles where id = auth.uid() and deleted_at is null;
  r := coalesce(r,'');
  if auth.uid() is null then return new; end if; -- service key / SQL editor
  -- Accounting still stamps bank file / payslip release on approved runs; only the
  -- status and totals of an approved run are locked to admin / AGM.
  if old.status = 'approved' and r not in ('admin','agm')
     and (new.status is distinct from old.status or new.totals is distinct from old.totals) then
    raise exception 'Only admin or the AGM can change an approved payroll run';
  end if;
  if new.status is distinct from old.status then
    if new.status = 'approved' and r not in ('admin','agm') then
      raise exception 'Only admin or the AGM can approve a payroll run';
    end if;
    if new.status = 'reviewed' and r not in ('admin','accounting','accounting_officer') then
      raise exception 'Only Accounting can mark a payroll run reviewed';
    end if;
  end if;
  return new;
end $$;
drop trigger if exists trg_payroll_run_status_guard on public.payroll_runs;
create trigger trg_payroll_run_status_guard before update on public.payroll_runs
  for each row execute function public.payroll_run_status_guard();

commit;
