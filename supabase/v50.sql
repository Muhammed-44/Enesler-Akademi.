create or replace function public.ea_teacher_ids(u uuid) returns setof uuid
language sql stable security definer set search_path = public as $$
select p.teacher_id from public.profiles p where p.id = u and p.teacher_id is not null
union select coalesce(g.owner_id, m.group_id) from public.chat_group_members m left join public.chat_groups g on g.id = m.group_id where m.user_id = u and (g.id is not null or exists (select 1 from public.profiles t where t.id = m.group_id and t.role = 'teacher'));
$$;
create or replace function public.ea_teacher_ok(u uuid, t uuid) returns boolean
language sql stable security definer set search_path = public as $$
select public.ea_any_admin_id(u) or not exists (select 1 from public.profiles where id = u and role = 'student') or t in (select public.ea_teacher_ids(u)) or (select count(*) from public.ea_teacher_ids(u)) < 6;
$$;
do $$
declare c text;
begin
for c in select conname from pg_constraint where conrelid = 'public.chat_group_members'::regclass and contype = 'f' and confrelid = 'public.chat_groups'::regclass loop
execute format('alter table public.chat_group_members drop constraint %I', c);
end loop;
end $$;
create or replace function public.ea_members_clean() returns trigger
language plpgsql security definer set search_path = public as $$
begin
delete from public.chat_group_members where group_id = old.id;
return null;
end $$;
drop trigger if exists ea_members_clean on public.chat_groups;
create trigger ea_members_clean after delete on public.chat_groups for each row execute function public.ea_members_clean();
drop trigger if exists ea_members_clean on public.profiles;
create trigger ea_members_clean after delete on public.profiles for each row execute function public.ea_members_clean();
create or replace function public.ea_member_guard() returns trigger
language plpgsql security definer set search_path = public as $$
declare t uuid;
begin
select g.owner_id into t from public.chat_groups g where g.id = new.group_id;
if t is null then select p.id into t from public.profiles p where p.id = new.group_id and p.role = 'teacher'; end if;
if t is null then raise exception 'EA_NO_CLASS'; end if;
perform pg_advisory_xact_lock(hashtext('tch' || new.user_id::text));
if not public.ea_teacher_ok(new.user_id, t) then raise exception 'EA_TEACHER_LIMIT'; end if;
return new;
end $$;
drop trigger if exists ea_member_guard on public.chat_group_members;
create trigger ea_member_guard before insert on public.chat_group_members for each row execute function public.ea_member_guard();
create or replace function public.ea_my_student(uid uuid) returns boolean
language sql stable security definer set search_path = public as $$
select exists (select 1 from public.profiles p where p.id = uid and p.role = 'student' and auth.uid() in (select public.ea_teacher_ids(uid)));
$$;
create or replace function public.my_teachers() returns json
language sql stable security definer set search_path = public as $$
select json_build_object('max', 6, 'list', coalesce((select json_agg(json_build_object('id', t.id, 'name', t.name, 'main', t.id is not distinct from me.teacher_id, 'room', t.id is not distinct from me.teacher_id or exists (select 1 from public.chat_group_members m where m.group_id = t.id and m.user_id = me.id), 'gname', (select s.gname from public.class_settings s where s.teacher_id = t.id), 'classes', coalesce((select json_agg(g.name order by g.name) from public.chat_groups g join public.chat_group_members m on m.group_id = g.id where g.owner_id = t.id and m.user_id = me.id), '[]'::json)) order by t.name) from public.profiles t where t.id in (select public.ea_teacher_ids(me.id))), '[]'::json)) from public.profiles me where me.id = auth.uid();
$$;
create or replace function public.leave_teacher(t uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
if not exists (select 1 from public.profiles where id = auth.uid() and role = 'student') then raise exception 'EA_NOT_ALLOWED'; end if;
delete from public.chat_group_members m where m.user_id = auth.uid() and (m.group_id = t or m.group_id in (select g.id from public.chat_groups g where g.owner_id = t));
update public.profiles set teacher_id = null where id = auth.uid() and teacher_id = t;
end $$;
create or replace function public.join_class(code text, cname text default null) returns text
language plpgsql security definer set search_path = public as $$
declare t public.profiles; g public.chat_groups; me public.profiles; k text; want text;
begin
if auth.uid() is null then raise exception 'EA_AUTH'; end if;
if (select count(*) from public.class_join_fail where user_id = auth.uid() and at > now() - interval '10 minutes') >= 5 then return 'ERR_WAIT'; end if;
k := upper(regexp_replace(coalesce(code, ''), '\s', '', 'g'));
select * into me from public.profiles where id = auth.uid();
select * into t from public.profiles where role = 'teacher' and class_code = k and public.ea_code_fresh(code_at);
if t.id is not null then
select gname into want from public.class_settings where teacher_id = t.id;
if public.ea_norm(want) <> '' and cname is null then return 'NEED'; end if;
if public.ea_norm(want) <> '' and public.ea_norm(want) <> public.ea_norm(cname) then
insert into public.class_join_fail (user_id) values (auth.uid());
return 'ERR_NAME';
end if;
if me.role is distinct from 'student' or me.teacher_id = t.id then return t.name; end if;
perform pg_advisory_xact_lock(hashtext('tch' || me.id::text));
if not public.ea_teacher_ok(me.id, t.id) then return 'ERR_FULL'; end if;
if me.teacher_id is null then
delete from public.chat_group_members where group_id = t.id and user_id = me.id;
update public.profiles set teacher_id = t.id where id = me.id;
else
insert into public.chat_group_members (group_id, user_id, added_by) values (t.id, me.id, t.id) on conflict do nothing;
end if;
return t.name;
end if;
select * into g from public.chat_groups where chat_groups.code = k and public.ea_code_fresh(code_at);
if g.id is null then
insert into public.class_join_fail (user_id) values (auth.uid());
return 'ERR_CODE';
end if;
if cname is null then return 'NEED'; end if;
if public.ea_norm(g.name) <> public.ea_norm(cname) then
insert into public.class_join_fail (user_id) values (auth.uid());
return 'ERR_NAME';
end if;
if not public.ea_teacher_ok(me.id, g.owner_id) then return 'ERR_FULL'; end if;
if g.owner_id <> auth.uid() then
insert into public.chat_group_members (group_id, user_id, added_by) values (g.id, auth.uid(), g.owner_id) on conflict do nothing;
end if;
return 'G|' || g.name;
end $$;
create or replace function public.class_members(cls uuid) returns table (id uuid, username text, name text, role text, muted_until timestamptz)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_variable
declare g public.chat_groups;
begin
if not public.ea_in_class(cls) then raise exception 'EA_NOT_ALLOWED'; end if;
select * into g from public.chat_groups where chat_groups.id = cls;
if g.id is not null then
return query select p.id, p.username, p.name, case when p.id = g.owner_id then 'teacher' else p.role end, (select m.until from public.class_mutes m where m.teacher_id = cls and m.user_id = p.id and m.until > now()) from public.profiles p where p.id = g.owner_id or p.id in (select gm.user_id from public.chat_group_members gm where gm.group_id = cls) order by (p.id = g.owner_id) desc, p.name;
return;
end if;
return query select p.id, p.username, p.name, case when p.id = cls then 'teacher' else p.role end, (select m.until from public.class_mutes m where m.teacher_id = cls and m.user_id = p.id and m.until > now()) from public.profiles p where p.id = cls or p.teacher_id = cls or p.id in (select gm.user_id from public.chat_group_members gm where gm.group_id = cls) order by (p.id = cls) desc, p.name;
end $$;
create or replace function public.add_class_member(cls uuid, uname text) returns text
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare t public.profiles; me public.profiles; g public.chat_groups;
begin
if not public.ea_can_mod(cls) then raise exception 'EA_NOT_ALLOWED'; end if;
select * into t from public.profiles where lower(username) = lower(trim(both '@ ' from uname));
if t.id is null then raise exception 'EA_NO_USER'; end if;
select * into me from public.profiles where id = auth.uid();
select * into g from public.chat_groups where id = cls;
if g.id is not null then
if t.id = g.owner_id or exists (select 1 from public.chat_group_members where group_id = cls and user_id = t.id) then raise exception 'EA_ALREADY'; end if;
insert into public.chat_group_members (group_id, user_id, added_by) values (cls, t.id, me.id);
insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (t.id, me.id, 'class_add', me.username, me.name, g.name);
return t.name;
end if;
if not exists (select 1 from public.profiles where id = cls and role = 'teacher') then raise exception 'EA_NO_CLASS'; end if;
if t.role = 'teacher' then raise exception 'EA_IS_TEACHER'; end if;
if t.teacher_id = cls or exists (select 1 from public.chat_group_members m where m.group_id = cls and m.user_id = t.id) then raise exception 'EA_ALREADY'; end if;
if not public.ea_teacher_ok(t.id, cls) then raise exception 'EA_TEACHER_LIMIT'; end if;
if t.teacher_id is null then update public.profiles set teacher_id = cls where id = t.id; else insert into public.chat_group_members (group_id, user_id, added_by) values (cls, t.id, me.id); end if;
insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (t.id, me.id, 'class_add', me.username, me.name, (select name from public.profiles where id = cls));
return t.name;
end $$;
create or replace function public.create_classes(names text[]) returns integer
language plpgsql security definer set search_path = public as $$
declare x text; gid uuid; n integer := 0; c integer;
begin
if not exists (select 1 from public.profiles where id = auth.uid() and role = 'teacher') then raise exception 'EA_NOT_ALLOWED'; end if;
perform pg_advisory_xact_lock(hashtext('cls' || auth.uid()::text));
select count(*) into c from public.chat_groups where owner_id = auth.uid();
foreach x in array coalesce(names, '{}'::text[]) loop
x := left(trim(coalesce(x, '')), 40);
continue when public.ea_norm(x) = '';
continue when exists (select 1 from public.chat_groups where owner_id = auth.uid() and public.ea_norm(name) = public.ea_norm(x));
if c + n >= 20 and not public.ea_any_admin_id(auth.uid()) then raise exception 'EA_LIMIT'; end if;
insert into public.chat_groups (owner_id, name, code, created_at) values (auth.uid(), x, public.ea_new_code(), clock_timestamp()) returning id into gid;
insert into public.class_settings (teacher_id, gname, updated_at) values (gid, x, now()) on conflict (teacher_id) do update set gname = excluded.gname;
n := n + 1;
end loop;
return n;
end $$;
create or replace function public.create_chat_group(gname text) returns uuid
language plpgsql security definer set search_path = public as $$
declare me public.profiles; gid uuid;
begin
select * into me from public.profiles where id = auth.uid();
if me.id is null then raise exception 'EA_NO_PROFILE'; end if;
if not (me.role = 'teacher' or public.ea_is_admin()) then raise exception 'EA_NOT_ALLOWED'; end if;
gname := left(trim(coalesce(gname, '')), 40);
if gname = '' then raise exception 'EA_EMPTY'; end if;
if not public.ea_any_admin_id(auth.uid()) and (select count(*) from public.chat_groups where owner_id = me.id) >= 20 then raise exception 'EA_LIMIT'; end if;
if exists (select 1 from public.chat_groups where owner_id = me.id and created_at > now() - interval '5 seconds') then raise exception 'EA_TOO_FAST'; end if;
insert into public.chat_groups (owner_id, name, code) values (me.id, gname, public.ea_new_code()) returning id into gid;
insert into public.class_settings (teacher_id, gname, updated_at) values (gid, gname, now()) on conflict (teacher_id) do update set gname = excluded.gname;
return gid;
end $$;
create or replace function public.teacher_classes() returns json
language plpgsql security definer set search_path = public as $$
begin
if not exists (select 1 from public.profiles where id = auth.uid() and role = 'teacher') then raise exception 'EA_NOT_ALLOWED'; end if;
perform public.ea_refresh_codes();
return json_build_object(
'classes', coalesce((select json_agg(json_build_object('id', g.id, 'name', g.name, 'code', g.code, 'expires', g.code_at + interval '24 hours', 'members', coalesce((select json_agg(m.user_id) from public.chat_group_members m join public.profiles p on p.id = m.user_id where m.group_id = g.id and p.role = 'student'), '[]'::json)) order by g.created_at, g.name) from public.chat_groups g where g.owner_id = auth.uid()), '[]'::json),
'max', case when public.ea_any_admin_id(auth.uid()) then null else 20 end, 'students', coalesce((select json_agg(json_build_object('id', p.id, 'username', p.username, 'name', p.name, 'cls', p.cls, 'main', p.teacher_id is not distinct from auth.uid() or exists (select 1 from public.chat_group_members x where x.group_id = auth.uid() and x.user_id = p.id)) order by p.name) from public.profiles p where public.ea_my_student(p.id)), '[]'::json));
end $$;
create or replace function public.my_chat_groups() returns json
language sql stable security definer set search_path = public as $$
select json_build_object('groups', coalesce((select json_agg(json_build_object('id', g.id, 'name', g.name, 'owner_id', g.owner_id, 'owner', p.name, 'mine', g.owner_id = auth.uid(), 'code', case when public.ea_can_mod(g.id) then g.code end, 'members', (select count(*) from public.ea_chat_people(g.id))) order by g.created_at) from (select c.id, c.name, c.owner_id, c.code, c.created_at from public.chat_groups c union all select o.id, coalesce(nullif(trim(s.gname), ''), o.name), o.id, null, o.created_at from public.chat_group_members x join public.profiles o on o.id = x.group_id and o.role = 'teacher' left join public.class_settings s on s.teacher_id = o.id where x.user_id = auth.uid()) g join public.profiles p on p.id = g.owner_id where public.ea_in_class(g.id)), '[]'::json), 'closed', coalesce((select json_agg(c.cls) from public.chat_closed c), '[]'::json), 'can_create', exists (select 1 from public.profiles where id = auth.uid() and role = 'teacher') or public.ea_is_admin(), 'super', public.ea_is_super(), 'class_code', (select class_code from public.profiles where id = auth.uid() and role = 'teacher'));
$$;
revoke all on function public.ea_teacher_ids(uuid) from public, anon, authenticated;
revoke all on function public.ea_teacher_ok(uuid, uuid) from public, anon, authenticated;
revoke all on function public.ea_members_clean() from public, anon, authenticated;
revoke all on function public.ea_member_guard() from public, anon, authenticated;
revoke all on function public.ea_my_student(uuid) from public, anon, authenticated;
revoke all on function public.my_teachers() from public, anon;
revoke all on function public.leave_teacher(uuid) from public, anon;
revoke all on function public.join_class(text, text) from public, anon;
grant execute on function public.my_teachers() to authenticated;
grant execute on function public.leave_teacher(uuid) to authenticated;
grant execute on function public.join_class(text, text) to authenticated;
notify pgrst, 'reload schema';
select 'v50_kurulum_tamam' as sonuc;
