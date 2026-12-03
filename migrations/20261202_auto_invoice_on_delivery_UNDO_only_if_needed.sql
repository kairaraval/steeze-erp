-- UNDO for 15 — stops auto-invoicing on delivery. Invoices already created stay
-- (delete them by hand from Finance → Invoices if needed).
drop trigger if exists trg_so_delivered_invoice on public.sales_orders;
drop trigger if exists trg_lead_delivered_invoice on public.leads;
drop function if exists public.on_so_delivered_invoice();
drop function if exists public.on_lead_delivered_invoice();
drop function if exists public.create_delivery_invoice(uuid);
