-- Block sign-ups from emails that were never invited.
--
-- Before: the login screen checked for an invite, but the database did not.
-- Anyone calling Supabase sign-up directly got a staff profile with the
-- 'manager' role. Now the database itself refuses a new account unless the
-- email is in pending_invites (staff) or pending_client_invites (client).
--
-- Existing accounts are untouched. Invited staff and clients sign up as before.
--
-- Applied to the live database on 30 Nov 2026 (run by kaira in the Supabase SQL editor).

CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_role text;
  v_client uuid;
  v_cname  text;
begin
  -- 1) Client invite takes priority: create a client_users link, NOT a staff profile.
  select client_id, name into v_client, v_cname
    from public.pending_client_invites
    where lower(email) = lower(new.email)
    limit 1;

  if v_client is not null then
    insert into public.client_users (id, client_id, name, email)
    values (new.id, v_client,
            coalesce(new.raw_user_meta_data->>'name', v_cname, split_part(new.email,'@',1)),
            new.email)
    on conflict (id) do nothing;
    delete from public.pending_client_invites where lower(email) = lower(new.email);
    return new;
  end if;

  -- 2) Staff signup: only with an invite. No invite -> refuse the account.
  select role into v_role from public.pending_invites where lower(email) = lower(new.email) limit 1;
  if v_role is null then
    raise exception 'Steeze OS is invite-only: % has no invite.', new.email
      using errcode = '42501';
  end if;
  insert into public.profiles (id, email, name, role)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'name', split_part(new.email,'@',1)), v_role)
  on conflict (id) do nothing;
  delete from public.pending_invites where lower(email) = lower(new.email);
  return new;
end;
$function$;
