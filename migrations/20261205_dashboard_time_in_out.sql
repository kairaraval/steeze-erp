-- Applied live 2026-12-05 (kaira OK) via Supabase SQL editor. Source: db-fixes/18.
-- 18 · Dashboard Time In / Time Out (kaira's attendance guidelines, 2026-12-05).
--
-- Since db-fix 17 only HR / payroll / production supervisor can write biometric punches.
-- This lets an employee record their OWN Time In / Time Out from My Profile, only:
--   • for their own employee record,
--   • marked source = 'dashboard',
--   • stamped with the current time (±5 minutes, so nobody can back-date a punch),
--   • while management has switched it on for them in Attendance → Dashboard clock-in
--     (payroll_config 'dashboard_clock': mode 'all', or 'selected' with their id).
-- Employees can also read their own punches (to see today's In/Out). Nothing else changes.

begin;

create or replace function public.dash_clock_allowed(emp uuid)
 returns boolean language sql stable security definer set search_path to 'public' as $$
  select coalesce((select case value->>'mode'
                            when 'all' then true
                            when 'selected' then (value->'employee_ids') ? emp::text
                            else false end
                   from public.payroll_config where key = 'dashboard_clock'), false)
$$;
revoke execute on function public.dash_clock_allowed(uuid) from public, anon;
grant execute on function public.dash_clock_allowed(uuid) to authenticated;

create policy attendance_punches_own_dashboard_insert on public.attendance_punches for insert to authenticated
  with check (employee_id in (select public.my_employee_ids())
              and source = 'dashboard'
              and punch_ts between now() - interval '5 minutes' and now() + interval '5 minutes'
              and public.dash_clock_allowed(employee_id));
create policy attendance_punches_own_read on public.attendance_punches for select to authenticated
  using (employee_id in (select public.my_employee_ids()));

commit;
