-- Build 1052 — Team Chat: the AGM (Lalyn) is no longer automatically in every
-- members-only channel. Only admins still see every channel. Everyone else,
-- the AGM included, sees a members-only channel only when ticked as a member.
--
-- Step 1 keeps today's access exactly as it is: the AGM is added as a real
-- member of every members-only channel that exists right now, so she loses
-- nothing she can already see. Only channels created (or made private) after
-- this runs will leave her out unless she is ticked.
--
-- The AGM keeps her other chat powers (create channels, manage members,
-- delete messages): chat_is_manager() is not changed.

begin;

-- 1. Keep existing channels as they are for the AGM.
insert into public.chat_channel_members (channel_id, profile_id, added_by)
select c.id, p.id, null
from public.chat_channels c
cross join public.profiles p
where c.visibility = 'members'
  and p.role = 'agm' and p.deleted_at is null
on conflict (channel_id, profile_id) do nothing;

-- 2. Who sees every members-only channel without being ticked: admins only.
create or replace function public.chat_sees_all()
 returns boolean
 language sql
 stable security definer
 set search_path to 'public'
as $function$
  select exists(select 1 from profiles where id = auth.uid() and role = 'admin' and deleted_at is null)
$function$;

-- 3. Message access (read/post/react) follows the same rule.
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
      or exists(select 1 from profiles p where p.id = auth.uid() and p.role = 'admin' and p.deleted_at is null)
    )
  )
$function$;

-- 4. Channel list visibility follows the same rule.
drop policy chat_chan_visible on public.chat_channels;
create policy chat_chan_visible on public.chat_channels
  as restrictive
  for select
  to public
  using (((coalesce(visibility, 'open'::text) = 'open'::text) or chat_is_member(id) or chat_sees_all()));

commit;
