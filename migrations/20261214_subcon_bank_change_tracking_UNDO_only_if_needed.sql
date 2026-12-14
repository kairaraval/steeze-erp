-- Undo db-fixes/23 (subcon bank change tracking)
begin;
drop trigger if exists trg_subcons_track_bank_change on public.subcons;
drop function if exists public.subcons_track_bank_change();
alter table public.subcons drop column if exists bank_prev, drop column if exists bank_changed_by, drop column if exists bank_changed_at;
commit;
