-- UNDO for 20261206_import_shipments.sql. Deletes every shipment record and the three PO columns.
begin;
drop table if exists public.import_shipments;
drop function if exists public.import_shipments_assign_number();
drop function if exists public.import_shipments_touch();
alter table public.purchase_orders
  drop column if exists reimburse_rfp_id,
  drop column if exists card_holder_id,
  drop column if exists is_import;
commit;
