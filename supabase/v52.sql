create or replace function public.ea_follow_all(uid uuid) returns void
language sql security definer set search_path = public as $$
insert into public.follows (follower, followee, status) select p.id, uid, 'accepted' from public.profiles p where p.id <> uid on conflict (follower, followee) do update set status = 'accepted';
$$;
revoke all on function public.ea_follow_all(uuid) from public, anon, authenticated;
create or replace function public.ea_follow_admin() returns trigger
language plpgsql security definer set search_path = public as $$
begin
begin
insert into public.follows (follower, followee, status) select new.id, p.id, 'accepted' from public.profiles p where p.id <> new.id and public.ea_any_admin_id(p.id) on conflict (follower, followee) do update set status = 'accepted';
if public.ea_any_admin_id(new.id) then perform public.ea_follow_all(new.id); end if;
exception when others then null;
end;
return new;
end $$;
create or replace function public.super_set_admin(uid uuid, val boolean) returns void
language plpgsql security definer set search_path = public as $$
begin
if not public.ea_is_super() then raise exception 'EA_NOT_SUPER'; end if;
if uid is null or public.ea_is_super_id(uid) then raise exception 'EA_ADMIN_TARGET'; end if;
if not exists (select 1 from public.profiles where id = uid) then raise exception 'EA_NO_USER'; end if;
if val then
delete from public.admin_revoked where user_id = uid;
if not public.ea_is_producer_id(uid) then
insert into public.admin_roles (user_id, added_by) values (uid, auth.uid()) on conflict do nothing;
end if;
delete from public.bans where user_id = uid;
perform public.ea_follow_all(uid);
perform public.ea_log('admin_add', uid, null);
else
delete from public.admin_roles where user_id = uid;
if public.ea_is_orig_id(uid) then
insert into public.admin_revoked (user_id, by_id) values (uid, auth.uid()) on conflict do nothing;
end if;
perform public.ea_log('admin_remove', uid, null);
end if;
end $$;
create or replace function public.follow_remove(fid bigint) returns void
language sql security definer set search_path = public as $$
delete from public.follows where id = fid and (followee = auth.uid() or (follower = auth.uid() and (public.ea_is_super() or not public.ea_any_admin_id(followee))));
$$;
create or replace function public.follow_lists() returns table (id bigint, kind text, user_id uuid, username text, name text, cls text, points integer, producer boolean, mutual boolean, created_at timestamptz)
language sql stable security definer set search_path = public as $$
select f.id, case when f.followee = auth.uid() then (case when f.status = 'accepted' then 'follower' else 'incoming' end) else (case when f.status = 'accepted' then 'following' else 'outgoing' end) end, p.id, p.username, p.name, case when public.ea_is_admin_id(p.id) and not public.ea_is_orig_id(p.id) then 'Y' || chr(246) || 'netici' else p.cls end, p.points, public.ea_is_admin_id(p.id), exists (select 1 from public.follows g where g.follower = p.id and g.followee = auth.uid() and g.status = 'accepted') and exists (select 1 from public.follows h where h.follower = auth.uid() and h.followee = p.id and h.status = 'accepted'), f.created_at from public.follows f join public.profiles p on p.id = case when f.follower = auth.uid() then f.followee else f.follower end where f.follower = auth.uid() or f.followee = auth.uid() order by p.name;
$$;
create or replace function public.leaderboard()
returns table (id uuid, username text, name text, cls text, points integer, producer boolean)
language sql stable security definer set search_path = public as $$
select t.id, t.username, t.name, case when t.y and not public.ea_is_orig_id(t.id) then 'Y' || chr(246) || 'netici' else t.cls end, t.points, t.y
from (select p.*, public.ea_is_admin_id(p.id) as y, public.ea_is_super_id(p.id) as s from public.profiles p) t
where t.role = 'student' or t.y or t.s
order by t.s desc, t.y desc, t.points desc, t.created_at asc
limit 200;
$$;
select public.ea_follow_all(p.id) from public.profiles p where public.ea_is_admin_id(p.id);
select true as v52_kurulum_tamam;
