-- 21 · China imports: import POs paid by card + freight-forwarder shipments.
-- APPLIED to live 2026-12-06 (kaira approved via decision card). Undo: 20261206_import_shipments_UNDO_only_if_needed.sql
--
-- 1. purchase_orders gets three new, empty columns (no existing row changes):
--      is_import          – PO is an overseas (China) purchase
--      card_holder_id     – who paid it by credit card (kaira / Miko); company owes them
--      reimburse_rfp_id   – the payment request (RFP) that reimburses the card holder
-- 2. New table import_shipments: one row per forwarder shipment, tagging one or more
--    POs (po_ids), with tracking, status, dates, size and the freight fee. Freight paid
--    by an owner's card is reimbursed through reimburse_rfp_id; freight the company pays
--    the forwarder directly goes through a normal RFP (freight_rfp_id).
--    Numbers SHP-YYYY-MM-NNN are given by the database on insert and never change.
-- 3. Access: same as purchase_orders (any signed-in staff; non-staff locked out).
-- Freight forwarders are ordinary suppliers with kind = 'forwarder' (no change needed).

begin;

alter table public.purchase_orders
  add column if not exists is_import boolean not null default false,
  add column if not exists card_holder_id uuid references public.profiles(id) on delete set null,
  add column if not exists reimburse_rfp_id uuid references public.rfps(id) on delete set null;

create table if not exists public.import_shipments (
  id uuid primary key default gen_random_uuid(),
  number text,
  forwarder_id uuid references public.suppliers(id) on delete set null,
  tracking_no text default ''::text,
  mode text default 'sea'::text,              -- sea | air | courier
  status text not null default 'ordered'::text, -- ordered | shipped | arrived | delivered | cancelled
  po_ids uuid[] not null default '{}'::uuid[],
  ship_date date,
  eta date,
  arrived_at date,
  delivered_at date,
  cartons integer,
  weight_kg numeric,
  cbm numeric,
  freight_cost numeric not null default 0,
  freight_paid_by uuid references public.profiles(id) on delete set null, -- owner card; null = company pays forwarder
  freight_rfp_id uuid references public.rfps(id) on delete set null,
  reimburse_rfp_id uuid references public.rfps(id) on delete set null,
  attachments jsonb not null default '[]'::jsonb,
  notes text default ''::text,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid references public.profiles(id) on delete set null
);

create unique index if not exists import_shipments_number_key on public.import_shipments (number);
create index if not exists import_shipments_po_ids_idx on public.import_shipments using gin (po_ids);

create or replace function public.import_shipments_assign_number()
 returns trigger language plpgsql security definer set search_path to 'public' as $f$
declare v_month text; v_next int;
begin
  v_month := to_char((now() at time zone 'Asia/Manila')::date, 'YYYY-MM');
  perform pg_advisory_xact_lock(hashtext('import_shipments_number'));
  select coalesce(max((regexp_match(number, '-(\d+)$'))[1]::int), 0) + 1 into v_next
    from public.import_shipments where number like 'SHP-' || v_month || '-%';
  new.number := 'SHP-' || v_month || '-' || lpad(v_next::text, 3, '0');
  return new;
end; $f$;
revoke execute on function public.import_shipments_assign_number() from public, anon, authenticated;

create or replace function public.import_shipments_touch()
 returns trigger language plpgsql set search_path to 'public' as $f$
begin
  new.number := old.number;   -- number never changes
  new.updated_at := now();
  return new;
end; $f$;
revoke execute on function public.import_shipments_touch() from public, anon, authenticated;

drop trigger if exists trg_import_shipments_assign_number on public.import_shipments;
create trigger trg_import_shipments_assign_number before insert on public.import_shipments
  for each row execute function public.import_shipments_assign_number();
drop trigger if exists trg_import_shipments_touch on public.import_shipments;
create trigger trg_import_shipments_touch before update on public.import_shipments
  for each row execute function public.import_shipments_touch();

alter table public.import_shipments enable row level security;
create policy import_shipments_all on public.import_shipments
  as permissive for all to authenticated using (true) with check (true);
create policy staff_only_lockout on public.import_shipments
  as restrictive for all to public
  using ((select public.is_staff())) with check ((select public.is_staff()));

revoke all on public.import_shipments from anon;
grant select, insert, update, delete on public.import_shipments to authenticated;

commit;
