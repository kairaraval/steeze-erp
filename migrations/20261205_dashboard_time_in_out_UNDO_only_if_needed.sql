-- UNDO for 18: employees can no longer clock in from the dashboard.
begin;
drop policy if exists attendance_punches_own_dashboard_insert on public.attendance_punches;
drop policy if exists attendance_punches_own_read on public.attendance_punches;
drop function if exists public.dash_clock_allowed(uuid);
commit;
