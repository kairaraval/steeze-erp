-- db-fixes/23 — remember when a subcon's bank details change (Build 1121)
-- APPLIED live 2026-12-14 (kaira approved) via the Supabase SQL editor; dry-run trigger test rolled back.
-- Adds 3 columns to subcons and a trigger. When bank_name, bank_account_name or
-- bank_account_number is changed on an existing subcon that already had bank
-- details, it stamps when, who, and what the old details were. Payroll sheets
-- (Subcon Sewing / Cutting, also opened from the RFP) then show an amber
-- "Bank details changed on <date> by <name> · was: …" warning for 45 days.
-- No existing data is changed. Undo: 23_UNDO_only_if_needed.sql
begin;

alter table public.subcons
  add column if not exists bank_changed_at timestamptz,
  add column if not exists bank_changed_by uuid references public.profiles(id) on delete set null,
  add column if not exists bank_prev jsonb;

create or replace function public.subcons_track_bank_change()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if (coalesce(new.bank_name,'') is distinct from coalesce(old.bank_name,'')
      or coalesce(new.bank_account_name,'') is distinct from coalesce(old.bank_account_name,'')
      or coalesce(new.bank_account_number,'') is distinct from coalesce(old.bank_account_number,''))
     and (coalesce(old.bank_name,'') <> '' or coalesce(old.bank_account_name,'') <> '' or coalesce(old.bank_account_number,'') <> '')
  then
    new.bank_changed_at := now();
    new.bank_changed_by := auth.uid();
    new.bank_prev := jsonb_build_object(
      'bank_name', old.bank_name,
      'bank_account_name', old.bank_account_name,
      'bank_account_number', old.bank_account_number);
  else
    -- the app can't fake or clear the stamp
    new.bank_changed_at := old.bank_changed_at;
    new.bank_changed_by := old.bank_changed_by;
    new.bank_prev := old.bank_prev;
  end if;
  return new;
end $$;

drop trigger if exists trg_subcons_track_bank_change on public.subcons;
create trigger trg_subcons_track_bank_change
  before update on public.subcons
  for each row execute function public.subcons_track_bank_change();

commit;
