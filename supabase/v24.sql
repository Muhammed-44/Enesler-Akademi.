create table if not exists public.deletion_requests (user_id uuid primary key references public.profiles(id) on delete cascade, requested_at timestamptz not null default now(), delete_at timestamptz not null);
alter table public.deletion_requests enable row level security;
revoke all on public.deletion_requests from anon, authenticated;
create or replace function public.ea_purge_deletions() returns integer
language plpgsql security definer set search_path = public as $$
declare r record; n integer := 0;
begin
for r in select user_id from public.deletion_requests where delete_at <= now() order by delete_at limit 50 loop
begin
delete from auth.users where id = r.user_id;
delete from public.deletion_requests where user_id = r.user_id;
n := n + 1;
exception when others then null;
end;
end loop;
return n;
end $$;
create or replace function public.request_account_deletion() returns timestamptz
language plpgsql security definer set search_path = public as $$
declare a jsonb := coalesce(auth.jwt()->'amr', '[]'::jsonb); ok boolean; t timestamptz;
begin
if auth.uid() is null then raise exception 'EA_NOT_LOGGED_IN'; end if;
if public.ea_is_super() or public.ea_is_producer_id(auth.uid()) then raise exception 'EA_PROTECTED'; end if;
select exists (select 1 from jsonb_array_elements(case when jsonb_typeof(a) = 'array' then a else '[]'::jsonb end) e where e->>'method' in ('otp', 'magiclink') and coalesce((e->>'timestamp')::bigint, 0) > extract(epoch from now()) - 900) into ok;
if not ok then raise exception 'EA_NEED_CODE'; end if;
insert into public.deletion_requests (user_id, requested_at, delete_at) values (auth.uid(), now(), now() + interval '3 days') on conflict (user_id) do nothing;
select delete_at into t from public.deletion_requests where user_id = auth.uid();
perform public.ea_log('self_delete', auth.uid(), to_char(t, 'YYYY-MM-DD HH24:MI'));
return t;
end $$;
create or replace function public.cancel_account_deletion() returns void
language plpgsql security definer set search_path = public as $$
begin
if auth.uid() is null then raise exception 'EA_NOT_LOGGED_IN'; end if;
delete from public.deletion_requests where user_id = auth.uid();
perform public.ea_log('self_delete_cancel', auth.uid(), null);
end $$;
create or replace function public.my_deletion() returns timestamptz
language sql stable security definer set search_path = public as $$
select delete_at from public.deletion_requests where user_id = auth.uid();
$$;
create or replace function public.admin_suspend(uid uuid, why text) returns timestamptz
language plpgsql security definer set search_path = public as $$
declare t timestamptz := timestamptz '2999-01-01 00:00:00+00';
begin
if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
if coalesce(trim(why), '') = '' then raise exception 'EA_NO_REASON'; end if;
if uid = auth.uid() or public.ea_is_super_id(uid) then raise exception 'EA_ADMIN_TARGET'; end if;
if public.ea_is_admin_id(uid) and not public.ea_is_super() then raise exception 'EA_ADMIN_TARGET'; end if;
insert into public.bans (user_id, until, reason, by_id) values (uid, t, left(trim(why), 500), auth.uid())
on conflict (user_id) do update set until = excluded.until, reason = excluded.reason, by_id = excluded.by_id, created_at = now();
begin
update auth.users set banned_until = t where id = uid;
exception when others then null;
end;
perform public.ea_log('suspend', uid, trim(why));
return t;
end $$;
revoke all on function public.ea_purge_deletions() from public, anon;
revoke all on function public.request_account_deletion() from public, anon;
revoke all on function public.cancel_account_deletion() from public, anon;
revoke all on function public.my_deletion() from public, anon;
revoke all on function public.admin_suspend(uuid, text) from public, anon;
grant execute on function public.ea_purge_deletions() to authenticated;
grant execute on function public.request_account_deletion() to authenticated;
grant execute on function public.cancel_account_deletion() to authenticated;
grant execute on function public.my_deletion() to authenticated;
grant execute on function public.admin_suspend(uuid, text) to authenticated;
do $$ begin
create extension if not exists pg_cron;
perform cron.unschedule(jobid) from cron.job where jobname = 'ea_purge_deletions';
perform cron.schedule('ea_purge_deletions', '17 * * * *', 'select public.ea_purge_deletions()');
exception when others then null;
end $$;
select true as v24_kurulum_tamam;
