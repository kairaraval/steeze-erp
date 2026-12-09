-- UNDO for 20261209_marketing_studio_phase1.sql. Only if needed.
-- Puts the write rule back to admin/manager only and removes the Phase 1 columns.
-- WARNING: dropping the columns deletes any scripts, Drive links and approvals saved in them.
begin;

drop trigger if exists marketing_content_guard_approval on public.marketing_content;
drop function if exists public.marketing_content_guard_approval();

drop policy if exists mkt_content_write on public.marketing_content;
create policy mkt_content_write on public.marketing_content
  as permissive for all to authenticated
  using ((is_admin() OR is_manager()))
  with check ((is_admin() OR is_manager()));

drop index if exists public.idx_marketing_content_editor;
alter table public.marketing_content drop constraint if exists marketing_content_format_check;
alter table public.marketing_content
  drop column if exists approved_at,
  drop column if exists approved_by,
  drop column if exists editor_id,
  drop column if exists drive_url,
  drop column if exists script,
  drop column if exists format;

commit;
