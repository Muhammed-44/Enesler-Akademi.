create index if not exists admin_log_created_idx on public.admin_log (created_at desc, id);
create or replace function public.admin_log_page(q text default '', act text default '', lim integer default 20, off integer default 0)
returns table (id bigint, actor_name text, action text, target_name text, detail text, created_at timestamptz, actor_super boolean, total bigint)
language plpgsql stable security definer set search_path = public as $$
declare s text := lower(ltrim(trim(coalesce(q, '')), '@')); a text := coalesce(act, '');
begin
if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
lim := least(greatest(coalesce(lim, 20), 1), 100);
off := greatest(coalesce(off, 0), 0);
s := replace(replace(replace(s, '\', '\\'), '%', '\%'), '_', '\_');
return query
with base as (
select l.id as lid, l.created_at as lc from public.admin_log l
where (a = '' or l.action = a or (a = 'site' and l.action like 'site\_%'))
and (s = '' or lower(coalesce(l.actor_name, '')) like '%' || s || '%' or lower(coalesce(l.target_name, '')) like '%' || s || '%' or lower(coalesce(l.detail, '')) like '%' || s || '%')
), pg as (select lid, lc from base order by lc desc, lid desc limit lim offset off),
cnt as (select count(*) as c from base)
select l.id, l.actor_name, l.action, l.target_name, l.detail, l.created_at, public.ea_is_super_id(l.actor), (select c from cnt)
from pg join public.admin_log l on l.id = pg.lid
order by pg.lc desc, pg.lid desc;
end $$;
revoke all on function public.admin_log_page(text, text, integer, integer) from public, anon;
grant execute on function public.admin_log_page(text, text, integer, integer) to authenticated;
select true as v22_kurulum_tamam;
