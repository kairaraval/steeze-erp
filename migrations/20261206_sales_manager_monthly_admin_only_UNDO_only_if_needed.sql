-- UNDO db-fixes/20: restore the previous sales_manager_monthly policies.
begin;
drop policy if exists smm_admin_read  on public.sales_manager_monthly;
drop policy if exists smm_admin_write on public.sales_manager_monthly;
create policy smm_read on public.sales_manager_monthly
  as permissive for select to authenticated
  using (( SELECT is_staff() AS is_staff));
create policy smm_write on public.sales_manager_monthly
  as permissive for all to authenticated
  using ((EXISTS ( SELECT 1 FROM profiles p WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'agm'::text]))))))
  with check ((EXISTS ( SELECT 1 FROM profiles p WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'agm'::text]))))));
commit;
