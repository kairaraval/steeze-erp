-- Marketing Studio, Phase 1 — scripts, reel format, Drive reels, edit queue, approval.
-- NOT APPLIED YET. Run only after kaira approves (Supabase → SQL Editor).
-- Undo: 20261209_marketing_studio_phase1_UNDO_only_if_needed.sql
--
-- 1. New columns on marketing_content (all optional, existing posts unchanged):
--      format       reel | carousel | story | post
--      script       script + shot list for Miko and Dan
--      drive_url    link to the edited reel in Google Drive (video stays in Drive,
--                   so it never counts against Supabase egress)
--      editor_id    who is editing it (Dan's edit queue)
--      approved_by / approved_at   sign-off before scheduling
--    New statuses 'filming' and 'editing' need no change: status is free text.
--
-- 2. Fixes a pre-existing gap: the app lets the Video Editor create and move
--    content, but the write rule only allowed admin/manager, so Dan's saves were
--    rejected. The write rule now includes video_editor.
--
-- 3. Only admins (kaira, Miko) can give an approval. Enforced by a trigger,
--    because row rules can't limit single columns. Anyone who edits the post
--    may clear it (a new reel link resets the approval).
begin;

alter table public.marketing_content
  add column if not exists format text,
  add column if not exists script text,
  add column if not exists drive_url text,
  add column if not exists editor_id uuid references public.profiles(id) on delete set null,
  add column if not exists approved_by uuid references public.profiles(id) on delete set null,
  add column if not exists approved_at timestamp with time zone;

alter table public.marketing_content
  drop constraint if exists marketing_content_format_check;
alter table public.marketing_content
  add constraint marketing_content_format_check
  check (format is null or format in ('reel','carousel','story','post'));

create index if not exists idx_marketing_content_editor on public.marketing_content (editor_id);

drop policy if exists mkt_content_write on public.marketing_content;
create policy mkt_content_write on public.marketing_content
  as permissive for all to authenticated
  using ((select public.is_admin()) or (select public.is_manager())
         or exists (select 1 from public.profiles where id = (select auth.uid()) and role = 'video_editor'))
  with check ((select public.is_admin()) or (select public.is_manager())
         or exists (select 1 from public.profiles where id = (select auth.uid()) and role = 'video_editor'));

create or replace function public.marketing_content_guard_approval()
returns trigger
language plpgsql
security definer
set search_path to 'public'
as $$
begin
  -- Giving an approval needs an admin. Clearing one is allowed for anyone who
  -- can edit the post (the app clears it when a new cut replaces the approved reel).
  if new.approved_by is not null and (
       tg_op = 'INSERT'
       or new.approved_by is distinct from old.approved_by
       or new.approved_at is distinct from old.approved_at) then
    if not public.is_admin() then
      raise exception 'Only an admin can approve marketing content';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists marketing_content_guard_approval on public.marketing_content;
create trigger marketing_content_guard_approval
  before insert or update on public.marketing_content
  for each row execute function public.marketing_content_guard_approval();

commit;
