-- Undo 10_budget_request_reference_numbers.sql: removes the numbering rules
-- and clears the reference numbers again (the column itself stays, empty, as before).
begin;
drop trigger if exists trg_budget_requests_assign_number on public.budget_requests;
drop trigger if exists trg_budget_requests_keep_number on public.budget_requests;
drop function if exists public.budget_requests_assign_number();
drop function if exists public.budget_requests_keep_number();
drop index if exists public.budget_requests_number_key;
update public.budget_requests set number = null where number is not null;
commit;
