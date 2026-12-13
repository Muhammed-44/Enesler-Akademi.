create or replace function public.admin_unban(uid uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
delete from public.bans where user_id = uid;
begin
update auth.users set banned_until = null where id = uid;
exception when others then null;
end;
perform public.ea_log('unban', uid, null);
end $$;
drop function if exists public.admin_users();
create or replace function public.admin_users()
returns table (id uuid, username text, name text, role text, cls text, email text, created_at timestamptz, last_sign_in_at timestamptz, points integer, admin boolean, ban_until timestamptz, ban_reason text, is_super boolean)
language plpgsql stable security definer set search_path = public as $$
begin
if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
return query
select p.id, p.username, p.name, p.role, p.cls, u.email::text, p.created_at, u.last_sign_in_at, p.points,
public.ea_any_admin_id(p.id),
case when b.until > now() then b.until end, case when b.until > now() then b.reason end,
public.ea_is_super_id(p.id)
from public.profiles p
join auth.users u on u.id = p.id
left join public.bans b on b.user_id = p.id
order by public.ea_is_super_id(p.id) desc, public.ea_any_admin_id(p.id) desc, p.created_at desc;
end $$;
create or replace function public.delete_class_message(mid bigint) returns void
language plpgsql security definer set search_path = public as $$
declare m public.class_messages;
begin
select * into m from public.class_messages where id = mid;
if m.id is null then return; end if;
if m.teacher_id = auth.uid() or m.sender_id = auth.uid() then
delete from public.class_messages where id = mid;
elsif public.ea_is_admin() then
delete from public.class_messages where id = mid;
perform public.ea_log('msg_delete', m.sender_id, left(coalesce(m.body, ''), 120));
end if;
end $$;
create or replace function public.am_i_super() returns boolean
language sql stable security definer set search_path = public as $$
select public.ea_is_super();
$$;
create or replace function public.super_init() returns boolean
language plpgsql security definer set search_path = public as $$
declare me public.profiles;
begin
if not public.ea_is_super() then return false; end if;
select * into me from public.profiles where id = auth.uid();
if me.id is not null and me.name <> 'Enesler Akademi' then
update public.profiles set name = 'Enesler Akademi', points = 0 where id = me.id;
if not exists (select 1 from public.profiles where lower(username) = 'eneslerakademi' and id <> me.id) then
update public.profiles set username = 'EneslerAkademi' where id = me.id;
end if;
end if;
return true;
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
perform public.ea_log('admin_add', uid, null);
else
delete from public.admin_roles where user_id = uid;
if public.ea_is_orig_id(uid) then
insert into public.admin_revoked (user_id, by_id) values (uid, auth.uid()) on conflict do nothing;
end if;
perform public.ea_log('admin_remove', uid, null);
end if;
end $$;
create or replace function public.super_rename_user(uid uuid, newname text) returns text
language plpgsql security definer set search_path = public as $$
declare old text; n text := trim(both '@ ' from coalesce(newname, ''));
begin
if not public.ea_is_super() then raise exception 'EA_NOT_SUPER'; end if;
if n !~ '^[A-Za-z0-9._]{3,20}$' then raise exception 'EA_USERNAME_FORMAT'; end if;
select username into old from public.profiles where id = uid;
if old is null then raise exception 'EA_NO_USER'; end if;
if exists (select 1 from public.profiles where lower(username) = lower(n) and id <> uid) then raise exception 'EA_USERNAME_TAKEN'; end if;
update public.profiles set username = n where id = uid;
perform public.ea_log('rename', uid, old || ' -> ' || n);
return n;
end $$;
create or replace function public.admin_user_follows(uid uuid)
returns table (fid bigint, dir text, status text, other uuid, username text, name text)
language plpgsql stable security definer set search_path = public as $$
begin
if not public.ea_is_super() then raise exception 'EA_NOT_SUPER'; end if;
return query
select f.id, case when f.followee = uid then 'follower' else 'following' end, f.status, p.id, p.username, p.name
from public.follows f
join public.profiles p on p.id = case when f.followee = uid then f.follower else f.followee end
where f.followee = uid or f.follower = uid
order by f.created_at desc;
end $$;
create or replace function public.admin_remove_follow(fid bigint) returns void
language plpgsql security definer set search_path = public as $$
declare f public.follows;
begin
if not public.ea_is_super() then raise exception 'EA_NOT_SUPER'; end if;
select * into f from public.follows where id = fid;
if f.id is null then return; end if;
delete from public.follows where id = fid;
perform public.ea_log('follow_remove', f.followee, (select username from public.profiles where id = f.follower) || ' -> ' || (select username from public.profiles where id = f.followee));
end $$;
create or replace function public.admin_log_list()
returns table (id bigint, actor_name text, action text, target_name text, detail text, created_at timestamptz, actor_super boolean)
language plpgsql stable security definer set search_path = public as $$
begin
if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
return query
select l.id, l.actor_name, l.action, l.target_name, l.detail, l.created_at, public.ea_is_super_id(l.actor)
from public.admin_log l order by l.created_at desc limit 200;
end $$;
revoke all on function public.ea_email_hash(uuid) from public, anon;
revoke all on function public.ea_is_super_id(uuid) from public, anon;
revoke all on function public.ea_is_super() from public, anon;
revoke all on function public.ea_is_producer_id(uuid) from public, anon;
revoke all on function public.ea_is_orig_id(uuid) from public, anon;
revoke all on function public.ea_any_admin_id(uuid) from public, anon;
revoke all on function public.ea_log(text, uuid, text) from public, anon;
revoke all on function public.admin_users() from public, anon;
revoke all on function public.am_i_super() from public, anon;
revoke all on function public.super_init() from public, anon;
revoke all on function public.super_set_admin(uuid, boolean) from public, anon;
revoke all on function public.super_rename_user(uuid, text) from public, anon;
revoke all on function public.admin_user_follows(uuid) from public, anon;
revoke all on function public.admin_remove_follow(bigint) from public, anon;
revoke all on function public.admin_log_list() from public, anon;
grant execute on function public.ea_is_super() to authenticated;
grant execute on function public.admin_users() to authenticated;
grant execute on function public.am_i_super() to authenticated;
grant execute on function public.super_init() to authenticated;
grant execute on function public.super_set_admin(uuid, boolean) to authenticated;
grant execute on function public.super_rename_user(uuid, text) to authenticated;
grant execute on function public.admin_user_follows(uuid) to authenticated;
grant execute on function public.admin_remove_follow(bigint) to authenticated;
grant execute on function public.admin_log_list() to authenticated;
select true as v15c_kurulum_tamam;
