create index if not exists profiles_created_idx on public.profiles (created_at desc, id);
create index if not exists profiles_role_idx on public.profiles (role);
create index if not exists bans_until_idx on public.bans (until);
do $$ begin
create extension if not exists pg_trgm with schema extensions;
execute 'create index if not exists profiles_un_trgm on public.profiles using gin (lower(username) extensions.gin_trgm_ops)';
execute 'create index if not exists profiles_nm_trgm on public.profiles using gin (lower(coalesce(name, '''')) extensions.gin_trgm_ops)';
exception when others then null;
end $$;
create or replace function public.admin_users_page(q text default '', flt text default '', lim integer default 50, off integer default 0)
returns table (id uuid, username text, name text, role text, cls text, email text, created_at timestamptz, last_sign_in_at timestamptz, points integer, admin boolean, ban_until timestamptz, ban_reason text, is_super boolean, total bigint)
language plpgsql stable security definer set search_path = public as $$
declare s text := lower(trim(coalesce(q, ''))); f text := coalesce(flt, ''); em boolean;
begin
if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
lim := least(greatest(coalesce(lim, 50), 1), 100);
off := greatest(coalesce(off, 0), 0);
s := ltrim(s, '@');
em := position('@' in s) > 1;
s := replace(replace(replace(s, '\', '\\'), '%', '\%'), '_', '\_');
return query
with base as (
select p.id as pid, p.created_at as pc from public.profiles p
where (s = '' or (em and exists (select 1 from auth.users u2 where u2.id = p.id and u2.email = lower(trim(q))))
or (not em and (lower(p.username) like '%' || s || '%' or lower(coalesce(p.name, '')) like '%' || s || '%')))
and (f = '' or (f in ('student', 'teacher') and p.role = f)
or (f = 'ban' and exists (select 1 from public.bans b2 where b2.user_id = p.id and b2.until > now()))
or (f = 'admin' and (exists (select 1 from public.admin_roles r where r.user_id = p.id) or public.ea_is_orig_id(p.id) or public.ea_is_super_id(p.id))))
), pg as (select pid, pc from base order by pc desc, pid limit lim offset off),
cnt as (select count(*) as c from base)
select p.id, p.username, p.name, p.role, p.cls, u.email::text, p.created_at, u.last_sign_in_at, p.points,
public.ea_any_admin_id(p.id),
case when b.until > now() then b.until end, case when b.until > now() then b.reason end,
public.ea_is_super_id(p.id), (select c from cnt)
from pg join public.profiles p on p.id = pg.pid
join auth.users u on u.id = p.id
left join public.bans b on b.user_id = p.id
order by pg.pc desc, pg.pid;
end $$;
create or replace function public.admin_stats() returns json
language plpgsql stable security definer set search_path = public as $$
begin
if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
return json_build_object(
'total', (select count(*) from public.profiles),
'students', (select count(*) from public.profiles where role = 'student'),
'teachers', (select count(*) from public.profiles where role = 'teacher'),
'banned', (select count(*) from public.bans where until > now()),
'today', (select count(*) from public.profiles where created_at > now() - interval '1 day'));
end $$;
create or replace function public.admin_find_users(names text[]) returns table (id uuid, username text)
language plpgsql stable security definer set search_path = public as $$
begin
if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
return query select p.id, p.username from public.profiles p where lower(p.username) = any (select lower(ltrim(x, '@')) from unnest(names[1:500]) x);
end $$;
revoke all on function public.admin_users_page(text, text, integer, integer) from public, anon;
revoke all on function public.admin_stats() from public, anon;
revoke all on function public.admin_find_users(text[]) from public, anon;
grant execute on function public.admin_users_page(text, text, integer, integer) to authenticated;
grant execute on function public.admin_stats() to authenticated;
grant execute on function public.admin_find_users(text[]) to authenticated;
select true as v21_kurulum_tamam;
