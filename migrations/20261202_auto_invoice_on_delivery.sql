-- 15 — Auto-create an invoice when a project is delivered
-- ---------------------------------------------------------------------------
-- What it does
--   When a production Sales Order is delivered, the database creates a "Full"
--   invoice copied from the SO (lines, subtotal, VAT, total, payment terms,
--   payments already received, balance due) and pings the sales owner on the
--   lead ("Project delivered — invoice INV-… is ready for viewing"), which
--   shows in their inbox and as a push notification.
--
--   "Delivered" means either of:
--     * the SO's delivered date gets set for the first time (this is what the
--       existing "production job → Delivered" step already does), or
--     * the lead is moved into "Delivered - For Payment" / "Delivered & Paid".
--
--   It does NOT create one when the SO or lead already has any invoice that
--   isn't cancelled (e.g. accounting's downpayment invoice). Manual invoicing
--   is untouched. It only reacts to NEW deliveries — the ~258 older delivered
--   orders without invoices are left alone.
--
-- Why in the database: production/logistics staff mark jobs delivered, and
-- only admin/accounting may create invoices. The function runs with owner
-- rights (security definer) so the invoice is created no matter who marks it.
-- Sales can already view invoices on their own leads (invoices_select uses
-- is_my_lead(lead_id)); the invoice carries the lead id so that works.
--
-- Undo: 15_UNDO_only_if_needed.sql
-- ---------------------------------------------------------------------------

create or replace function public.create_delivery_invoice(p_so uuid)
returns uuid
language plpgsql
security definer
set search_path to 'public', 'pg_temp'
as $$
declare
  so      record;
  owner   uuid;
  mk      text := to_char(now() at time zone 'utc', 'YYYY-MM');
  seq     int;
  num     text;
  lines   jsonb;
  paid    numeric;
  bal     numeric;
  days    int := 0;
  m       text[];
  inv_id  uuid;
begin
  select * into so from sales_orders where id = p_so;
  if not found
     or so.deleted_at is not null or so.voided_at is not null
     or coalesce(so.status,'') = 'cancelled'
     or coalesce(so.kind,'production') <> 'production'
     or coalesce(so.total,0) <= 0 then
    return null;
  end if;

  -- An invoice already exists for this SO or its lead → keep it, do nothing.
  if exists (select 1 from invoices i
             where coalesce(i.status,'') <> 'cancelled'
               and (i.sales_order_id = so.id
                    or (so.lead_id is not null and i.lead_id = so.lead_id))) then
    return null;
  end if;

  -- Next INV-YYYY-MM-NNN (same scheme as the app: highest sequence + 1).
  perform pg_advisory_xact_lock(hashtext('invoice-number-' || mk));
  select coalesce(max((regexp_match(number, '-(\d+)$'))[1]::int), 0) + 1 into seq
    from invoices where number like 'INV-' || mk || '-%';
  num := 'INV-' || mk || '-' || lpad(seq::text, 3, '0');

  -- Copy SO lines in the invoice line shape.
  -- Text like "50 pcs" never breaks it: anything that isn't a plain number counts as 0.
  select coalesce(jsonb_agg(jsonb_build_object(
           'itemType',    coalesce(e->>'itemType', e->>'name', ''),
           'description', coalesce(nullif(e->>'description',''), e->>'category', ''),
           'quantity',    x.q,
           'pricePerItem',x.p,
           'withVat',     x.v,
           'lineTotal',   x.q * x.p * case when x.v then 1.12 else 1 end
         )), '[]'::jsonb)
    into lines
    from jsonb_array_elements(case when jsonb_typeof(so.items) = 'array' then so.items else '[]'::jsonb end) e
    cross join lateral (select
        case when coalesce(e->>'quantity', e->>'qty') ~ '^\s*-?\d+(\.\d+)?\s*$'
             then coalesce(e->>'quantity', e->>'qty')::numeric else 0 end as q,
        case when coalesce(e->>'pricePerItem', e->>'price') ~ '^\s*-?\d+(\.\d+)?\s*$'
             then coalesce(e->>'pricePerItem', e->>'price')::numeric else 0 end as p,
        lower(coalesce(e->>'withVat','')) in ('true','1','yes') as v) x
    where jsonb_typeof(e) = 'object';

  paid := coalesce(so.amount_paid, 0);
  bal  := greatest(0, coalesce(so.total,0) - paid);

  -- Due date = delivered date + payment terms ("Net 30", "30 days" …).
  m := regexp_match(lower(coalesce(so.payment_terms,'')), 'net\s*(\d+)');
  if m is null then m := regexp_match(lower(coalesce(so.payment_terms,'')), '(\d+)\s*days?'); end if;
  if m is not null then days := m[1]::int; end if;

  insert into invoices(number, sales_order_id, lead_id, client_id, client_name,
                       invoice_type, items, subtotal, discount, vat_amount, total,
                       amount_due, payments_received, balance_due, status,
                       issue_date, due_date, payment_terms, notes,
                       qb_invoice_number, qb_invoice_url, prepared_by)
  values (num, so.id, so.lead_id, so.client_id, so.client_name,
          'full', lines, coalesce(so.subtotal,0), coalesce(so.discount,0),
          coalesce(so.vat_amount,0), coalesce(so.total,0),
          bal, paid, bal, 'issued',
          (now() at time zone 'Asia/Manila')::date,
          coalesce(so.delivered_at, (now() at time zone 'Asia/Manila')::date) + days,
          so.payment_terms,
          'Auto-created when the project was delivered (from ' || so.number || ').',
          so.qb_invoice_number, so.qb_invoice_url, auth.uid())
  returning id into inv_id;

  -- Tell the sales owner (inbox + push via the existing mention trigger).
  if so.lead_id is not null then
    select coalesce(l.manager_id, so.manager_id) into owner from leads l where l.id = so.lead_id;
    insert into lead_activity(lead_id, actor_id, type, text, mentions)
    values (so.lead_id, auth.uid(), 'system',
            '📦🧾 Project delivered — invoice ' || num || ' is ready for viewing (balance due ₱'
              || to_char(bal, 'FM999,999,990.00') || ').',
            case when owner is not null then array[owner] else '{}'::uuid[] end);
  end if;

  return inv_id;
end;
$$;

revoke all on function public.create_delivery_invoice(uuid) from public, anon, authenticated;

-- Trigger 1: SO delivered date set for the first time.
create or replace function public.on_so_delivered_invoice()
returns trigger
language plpgsql
security definer
set search_path to 'public', 'pg_temp'
as $$
begin
  if NEW.delivered_at is not null and OLD.delivered_at is null then
    -- Never let an invoice problem block marking the project delivered.
    begin
      perform create_delivery_invoice(NEW.id);
    exception when others then
      raise warning 'auto invoice for SO % skipped: %', NEW.id, sqlerrm;
    end;
  end if;
  return NEW;
end;
$$;

drop trigger if exists trg_so_delivered_invoice on public.sales_orders;
create trigger trg_so_delivered_invoice
  after update of delivered_at on public.sales_orders
  for each row execute function on_so_delivered_invoice();

-- Trigger 2: lead moved into a Delivered stage.
create or replace function public.on_lead_delivered_invoice()
returns trigger
language plpgsql
security definer
set search_path to 'public', 'pg_temp'
as $$
declare s uuid;
begin
  if NEW.stage in ('delivered_pending','delivered_paid')
     and coalesce(OLD.stage,'') not in ('delivered_pending','delivered_paid') then
    for s in select id from sales_orders
             where lead_id = NEW.id and kind = 'production'
               and deleted_at is null and voided_at is null
             order by created_at limit 1
    loop
      begin
        perform create_delivery_invoice(s);
      exception when others then
        raise warning 'auto invoice for SO % skipped: %', s, sqlerrm;
      end;
    end loop;
  end if;
  return NEW;
end;
$$;

drop trigger if exists trg_lead_delivered_invoice on public.leads;
create trigger trg_lead_delivered_invoice
  after update of stage on public.leads
  for each row execute function on_lead_delivered_invoice();
