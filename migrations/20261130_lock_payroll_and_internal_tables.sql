-- Lock down payroll and other internal tables.
-- Applied to the live database on 30 Nov 2026 (Supabase SQL editor).
--
-- Problem: 38 tables had two "OR" rules: "any signed-in user" OR "staff".
-- Because either rule was enough, the staff rule did nothing, and any
-- signed-in account (including client portal accounts and future
-- non-staff accounts) could read and change payroll, checks, month-end
-- close, attendance and more.
--
-- Part A: remove the "any signed-in user" rule on those 38 tables. The
-- existing staff-only rule stays, so every active staff member keeps exactly
-- the access they had. Client accounts lose access.
-- (payment_channels keeps its read rule: the client portal shows it.)
--
-- Part B: payroll runs and payslip lines (payroll_items, payroll_runs) are
-- limited to the payroll roles that see the Payroll Dashboard: admin, agm,
-- accounting, accounting_officer, hr, hr_admin. Every employee can still read
-- their OWN payslips in My Profile → Payslips. Payroll settings and tax
-- tables stay readable by staff, but only payroll roles can change them.

begin;

-- Part A
drop policy if exists "admin_contacts_all_authed" on public.admin_contacts;
drop policy if exists "admin_maintenance_log_all_authed" on public.admin_maintenance_log;
drop policy if exists "admin_permits_all_authed" on public.admin_permits;
drop policy if exists "admin_requests_all_authed" on public.admin_requests;
drop policy if exists "attendance_filings_all_authed" on public.attendance_filings;
drop policy if exists "attendance_punches_all_authed" on public.attendance_punches;
drop policy if exists "biometric_devices_all_authed" on public.biometric_devices;
drop policy if exists "cash_advance_activity_all_authed" on public.cash_advance_activity;
drop policy if exists "check_booklets_all_authed" on public.check_booklets;
drop policy if exists "checks_all_authed" on public.checks;
drop policy if exists "cutting_people_all_authed" on public.cutting_people;
drop policy if exists "dtr_days_all_authed" on public.dtr_days;
drop policy if exists "hr_requests_all_authed" on public.hr_requests;
drop policy if exists "inbox_stars_all_authed" on public.inbox_stars;
drop policy if exists "inhouse_sew_batches_all_authed" on public.inhouse_sew_batches;
drop policy if exists "inhouse_sew_logs_all_authed" on public.inhouse_sew_logs;
drop policy if exists "inhouse_sew_ops_all_authed" on public.inhouse_sew_ops;
drop policy if exists "mec_all_authed" on public.month_end_close;
drop policy if exists "office_item_log_all_authed" on public.office_item_log;
drop policy if exists "office_items_all_authed" on public.office_items;
drop policy if exists "payroll_config_all_authed" on public.payroll_config;
drop policy if exists "payroll_items_all_authed" on public.payroll_items;
drop policy if exists "payroll_runs_all_authed" on public.payroll_runs;
drop policy if exists "payroll_tax_tables_all_authed" on public.payroll_tax_tables;
drop policy if exists "ph_holidays_all_authed" on public.ph_holidays;
drop policy if exists "subcon_cut_payroll_batches_all_authed" on public.subcon_cut_payroll_batches;
drop policy if exists "subcon_cut_payroll_queue_all_authed" on public.subcon_cut_payroll_queue;
drop policy if exists "subcon_legacy_paid_all_authed" on public.subcon_legacy_paid;
drop policy if exists "subcon_payroll_batches_all_authed" on public.subcon_payroll_batches;
drop policy if exists "scpq_all_authed" on public.subcon_payroll_queue;
drop policy if exists "subcon_tasks_all_authed" on public.subcon_tasks;
drop policy if exists "subli_cut_assignments_all_authed" on public.subli_cut_assignments;
drop policy if exists "subli_cut_payroll_batches_all_authed" on public.subli_cut_payroll_batches;
drop policy if exists "subli_cut_payroll_queue_all_authed" on public.subli_cut_payroll_queue;
drop policy if exists "toolbox_initiatives_all_authed" on public.toolbox_initiatives;
drop policy if exists "tbma_all_authed" on public.toolbox_meeting_activity;
drop policy if exists "tbm_all_authed" on public.toolbox_meetings;
drop policy if exists "work_schedules_all_authed" on public.work_schedules;

-- Part B: helpers
create or replace function public.is_payroll_staff()
 returns boolean language sql stable security definer set search_path to 'public' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and deleted_at is null
                 and role in ('admin','agm','accounting','accounting_officer','hr','hr_admin'))
$$;
create or replace function public.my_employee_ids()
 returns setof uuid language sql stable security definer set search_path to 'public' as $$
  select id from public.employees where profile_id = auth.uid()
$$;
revoke execute on function public.is_payroll_staff() from public, anon;
revoke execute on function public.my_employee_ids() from public, anon;
grant execute on function public.is_payroll_staff() to authenticated;
grant execute on function public.my_employee_ids() to authenticated;

-- payroll_items: payroll roles do everything; employees read their own lines.
drop policy if exists "payroll_items_staff_lockout" on public.payroll_items;
create policy payroll_items_payroll_staff on public.payroll_items for all to authenticated
  using ((select public.is_payroll_staff())) with check ((select public.is_payroll_staff()));
create policy payroll_items_own_read on public.payroll_items for select to authenticated
  using (employee_id in (select public.my_employee_ids()));

-- payroll_runs: payroll roles do everything; employees read runs they are paid in.
drop policy if exists "payroll_runs_staff_lockout" on public.payroll_runs;
create policy payroll_runs_payroll_staff on public.payroll_runs for all to authenticated
  using ((select public.is_payroll_staff())) with check ((select public.is_payroll_staff()));
create policy payroll_runs_own_read on public.payroll_runs for select to authenticated
  using (exists (select 1 from public.payroll_items i
                 where i.run_id = payroll_runs.id and i.employee_id in (select public.my_employee_ids())));

-- payroll_config / payroll_tax_tables: staff read, payroll roles write.
drop policy if exists "payroll_config_staff_lockout" on public.payroll_config;
create policy payroll_config_staff_read on public.payroll_config for select to authenticated
  using ((select public.is_staff()));
create policy payroll_config_payroll_write on public.payroll_config for all to authenticated
  using ((select public.is_payroll_staff())) with check ((select public.is_payroll_staff()));
drop policy if exists "payroll_tax_tables_staff_lockout" on public.payroll_tax_tables;
create policy payroll_tax_tables_staff_read on public.payroll_tax_tables for select to authenticated
  using ((select public.is_staff()));
create policy payroll_tax_tables_payroll_write on public.payroll_tax_tables for all to authenticated
  using ((select public.is_payroll_staff())) with check ((select public.is_payroll_staff()));

commit;
