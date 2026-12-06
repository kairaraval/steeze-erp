-- db-fixes/20 — Sales Team Overview hand-entered monthly sales (sales_manager_monthly)
-- readable and editable by admins only (kaira & Miko). Approved by kaira 2026-12-06.
-- Before: any staff could read (smm_read); admin + AGM could write (smm_write, FOR ALL).
-- Only the Sales Team Overview page (admin-only since Build 1099) uses this table.
-- Sales YTD uses annual_sales_manual, which is NOT changed.
begin;
drop policy if exists smm_read  on public.sales_manager_monthly;
drop policy if exists smm_write on public.sales_manager_monthly;
create policy smm_admin_read on public.sales_manager_monthly
  as permissive for select to authenticated
  using ((select public.is_admin()));
create policy smm_admin_write on public.sales_manager_monthly
  as permissive for all to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));
commit;
