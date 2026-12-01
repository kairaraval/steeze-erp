-- UNDO for 20261201_chat_agm_not_auto_in_private_channels.sql
-- Gives the AGM automatic access to every members-only channel again.
-- (The explicit memberships added in step 1 are left in place; they are harmless.)
begin;
create or replace function public.chat_can_access(cid uuid)
 returns boolean
 language sql
 stable security definer
 set search_path to 'public'
as $function$
  select exists(
    select 1 from chat_channels c
    where c.id = cid and (
      coalesce(c.visibility,'open') = 'open'
      or exists(select 1 from chat_channel_members m where m.channel_id = c.id and m.profile_id = auth.uid())
      or exists(select 1 from profiles p where p.id = auth.uid() and p.role in ('admin','agm') and p.deleted_at is null)
    )
  )
$function$;
drop policy chat_chan_visible on public.chat_channels;
create policy chat_chan_visible on public.chat_channels
  as restrictive
  for select
  to public
  using (((coalesce(visibility, 'open'::text) = 'open'::text) or chat_is_member(id) or chat_is_manager()));
commit;
