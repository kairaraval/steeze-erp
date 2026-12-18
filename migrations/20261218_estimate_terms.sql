-- Applied live 2026-12-18 with kaira's OK (db-fixes/25).
-- 25: save the ticked Terms & Conditions per estimate (Build 1131).
-- Adds one nullable column; existing estimates keep showing the standard terms.
alter table public.estimates add column if not exists terms jsonb;
comment on column public.estimates.terms is 'Ticked Terms & Conditions: {"keys":[...], "custom":"..."}; null = standard terms';
notify pgrst, 'reload schema';
