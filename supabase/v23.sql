create or replace function public.claim_username(u text) returns text
language plpgsql security definer set search_path = public as $$
declare
cur text;
v text := trim(coalesce(u, ''));
begin
if auth.uid() is null then raise exception 'EA_NOT_LOGGED_IN'; end if;
select username into cur from public.profiles where id = auth.uid();
if cur is null then raise exception 'EA_NO_USER'; end if;
if cur !~ '^u[0-9a-f]{10}$' then raise exception 'EA_ALREADY_SET'; end if;
if v !~ '^[A-Za-z0-9._]{3,20}$' then raise exception 'EA_USERNAME_FORMAT'; end if;
if v ~ '^u[0-9a-f]{10}$' then raise exception 'EA_USERNAME_FORMAT'; end if;
if exists (select 1 from public.profiles where lower(username) = lower(v) and id <> auth.uid()) then raise exception 'EA_USERNAME_TAKEN'; end if;
update public.profiles set username = v where id = auth.uid();
update auth.users set raw_user_meta_data = coalesce(raw_user_meta_data, '{}'::jsonb) || jsonb_build_object('username', v) where id = auth.uid();
return v;
end $$;
revoke all on function public.claim_username(text) from public, anon;
grant execute on function public.claim_username(text) to authenticated;
select true as v23_kurulum_tamam;
