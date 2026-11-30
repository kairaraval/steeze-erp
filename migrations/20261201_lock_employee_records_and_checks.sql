-- Lock down employee records and checks.
-- Applied to the live database on 1 Dec 2026 (Supabase SQL editor, after kaira approved).
--
-- Before: every staff account could read all employee records, including
-- salary/rates, bank account numbers, SSS/PhilHealth/Pag-IBIG/TIN, birthday,
-- home address and emergency contacts, and every check (payee, amount).
--
-- After:
--  * employees: full records only for admin, AGM, accounting, accounting
--    officer, HR and HR admin (is_payroll_staff()). Every employee can still
--    read their OWN record (My Profile). Everyone else uses the new
--    employees_directory view: names, position, department and the few
--    fields boards and leave approvals need. No pay, bank, ID or contact data.
--  * checks and check booklets: only admin, AGM, accounting and accounting
--    officer (the roles with Check Monitoring).

begin;

create or replace function public.is_finance_staff()
 returns boolean language sql stable security definer set search_path to 'public' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and deleted_at is null
                 and role in ('admin','agm','accounting','accounting_officer'))
$$;
revoke execute on function public.is_finance_staff() from public, anon;
grant execute on function public.is_finance_staff() to authenticated;

-- employees: replace "any signed-in user" with HR/finance + own record.
-- (The restrictive staff_only_lockout rule stays on top of these.)
drop policy if exists "employees_all_authed" on public.employees;
create policy employees_hr_finance_all on public.employees for all to authenticated
  using ((select public.is_payroll_staff())) with check ((select public.is_payroll_staff()));
create policy employees_own_read on public.employees for select to authenticated
  using (
    profile_id = (select auth.uid())
    or lower(coalesce(work_email, '')) = lower(coalesce((select auth.jwt()) ->> 'email', '-'))
    or lower(coalesce(personal_email, '')) = lower(coalesce((select auth.jwt()) ->> 'email', '-'))
  );

-- Names-only staff list for everyone on staff. Runs as its owner so it can
-- read the table, but returns nothing unless the viewer is active staff, and
-- only these columns.
create or replace view public.employees_directory with (security_invoker = false) as
  select id, employee_number, first_name, middle_name, last_name, nickname, photo_url,
         position, department, status, is_active, rank, hire_date,
         profile_id, manager_id, approver_1_id, approver_2_id, schedule_id,
         created_at, deleted_at
    from public.employees
   where (select public.is_staff());
revoke all on public.employees_directory from public, anon;
grant select on public.employees_directory to authenticated;

-- checks / check booklets: finance roles only.
drop policy if exists "staff_only_lockout" on public.checks;
create policy checks_finance_all on public.checks for all to authenticated
  using ((select public.is_finance_staff())) with check ((select public.is_finance_staff()));
drop policy if exists "staff_only_lockout" on public.check_booklets;
create policy check_booklets_finance_all on public.check_booklets for all to authenticated
  using ((select public.is_finance_staff())) with check ((select public.is_finance_staff()));

commit;
