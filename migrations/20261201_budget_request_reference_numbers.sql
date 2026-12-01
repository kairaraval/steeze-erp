-- Budget Request reference numbers (BR-YYYY-MM-NNN).
--
-- The budget_requests table already has an empty "number" column. This:
--   1. Backfills every existing request (including ones in Trash) with
--      BR-<year>-<month>-NNN, by request date, oldest first. 57 rows as of 1 Dec 2026.
--   2. Makes the database give each NEW request the next free number for its
--      month as it is saved (same approach as Sales Order numbers), so two
--      requests at once can't get the same number.
--   3. Stops a number from being changed or cleared after it's assigned.
--   4. Adds a unique index so a number can never repeat.
-- No other data changes.

begin;

-- 1. Backfill
with ordered as (
  select id,
         'BR-' || to_char(date, 'YYYY-MM') || '-' ||
         lpad(row_number() over (partition by to_char(date, 'YYYY-MM') order by date, created_at, id)::text, 3, '0') as ref
    from public.budget_requests
   where number is null
)
update public.budget_requests b
   set number = o.ref
  from ordered o
 where b.id = o.id;

-- 2. Assign on insert
create or replace function public.budget_requests_assign_number()
 returns trigger language plpgsql security definer set search_path to 'public' as $f$
declare
  v_month text;
  v_next  int;
begin
  v_month := to_char(coalesce(new.date, (now() at time zone 'Asia/Manila')::date), 'YYYY-MM');
  perform pg_advisory_xact_lock(hashtext('budget_requests_number'));
  select coalesce(max((regexp_match(number, '-(\d+)$'))[1]::int), 0) + 1
    into v_next
    from public.budget_requests
   where number like 'BR-' || v_month || '-%';
  new.number := 'BR-' || v_month || '-' || lpad(v_next::text, 3, '0');
  return new;
end;
$f$;
revoke execute on function public.budget_requests_assign_number() from public, anon, authenticated;

drop trigger if exists trg_budget_requests_assign_number on public.budget_requests;
create trigger trg_budget_requests_assign_number
  before insert on public.budget_requests
  for each row execute function public.budget_requests_assign_number();

-- 3. Keep the number fixed once assigned
create or replace function public.budget_requests_keep_number()
 returns trigger language plpgsql set search_path to 'public' as $f$
begin
  if old.number is not null then
    new.number := old.number;
  end if;
  return new;
end;
$f$;
revoke execute on function public.budget_requests_keep_number() from public, anon, authenticated;

drop trigger if exists trg_budget_requests_keep_number on public.budget_requests;
create trigger trg_budget_requests_keep_number
  before update of number on public.budget_requests
  for each row execute function public.budget_requests_keep_number();

-- 4. Never repeat
create unique index if not exists budget_requests_number_key on public.budget_requests (number);

commit;
