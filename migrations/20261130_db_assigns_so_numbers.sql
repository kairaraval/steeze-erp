-- The database assigns Sales Order numbers.
-- Applied to the live database on 30 Nov 2026 (Supabase SQL editor).
--
-- Before: the browser picked the next number (highest SO-YYYY-MM-NNN + 1).
-- If two deals closed at nearly the same moment, both picked the same number;
-- the second save then failed and the app mistook it for "already created",
-- so that deal got no Sales Order until someone reopened it.
--
-- Now: just before a Sales Order is saved, the database takes a short lock and
-- gives it the next free number for its month (same SO-YYYY-MM-NNN format).
-- Two saves at once simply get consecutive numbers. Existing numbers are not
-- changed.

create or replace function public.sales_orders_assign_number()
 returns trigger language plpgsql security definer set search_path to 'public' as $f$
declare
  v_month text;
  v_next  int;
begin
  -- Month comes from the number the app proposed, else the SO date, else today (Manila).
  v_month := substring(new.number from '^SO-(\d{4}-\d{2})-');
  if v_month is null then
    v_month := to_char(coalesce(new.date, (now() at time zone 'Asia/Manila')::date), 'YYYY-MM');
  end if;
  -- One numbering at a time (released automatically when the save finishes).
  perform pg_advisory_xact_lock(hashtext('sales_orders_number'));
  select coalesce(max((regexp_match(number, '-(\d+)$'))[1]::int), 0) + 1
    into v_next
    from public.sales_orders
   where number like 'SO-' || v_month || '-%';
  new.number := 'SO-' || v_month || '-' || lpad(v_next::text, 3, '0');
  return new;
end;
$f$;
revoke execute on function public.sales_orders_assign_number() from public, anon, authenticated;

drop trigger if exists trg_sales_orders_assign_number on public.sales_orders;
create trigger trg_sales_orders_assign_number
  before insert on public.sales_orders
  for each row execute function public.sales_orders_assign_number();
