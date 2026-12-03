-- UNDO for 16 — stop syncing invoice Paid with the SO, and put the catch-up
-- invoices back exactly as they were before 16 ran.
drop trigger if exists trg_so_paid_sync_invoices on public.sales_orders;
drop function if exists public.sync_invoices_with_so_paid();

update invoices i
   set status = b.status, payments_received = b.payments_received,
       balance_due = b.balance_due, amount_due = b.amount_due
  from public._bak_16_invoices b
 where b.id = i.id;

drop table if exists public._bak_16_invoices;

-- Put the delivery auto-invoice back to always starting as Issued (as in 15).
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
