create or replace function public.send_class_message3(msg text, att text default null, att_name text default null, cls uuid default null) returns bigint
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare me public.profiles; target uuid; nid bigint; role_out text; is_img boolean := false; fmime text; fname text; u record; n int := 0; pro boolean; d0 timestamptz; cm int; cf int;
begin
select * into me from public.profiles where id = auth.uid();
if me.id is null then raise exception 'EA_NO_PROFILE'; end if;
if exists (select 1 from public.bans where user_id = me.id and until > now()) then raise exception 'EA_BANNED'; end if;
role_out := me.role;
if cls is not null then
if not public.ea_in_class(cls) then raise exception 'EA_NO_CLASS'; end if;
if not (exists (select 1 from public.profiles where id = cls and role = 'teacher') or exists (select 1 from public.chat_groups where id = cls)) then raise exception 'EA_NO_CLASS'; end if;
target := cls;
if exists (select 1 from public.chat_groups where id = cls and owner_id = me.id) then role_out := case when public.ea_is_admin() then 'admin' else 'teacher' end;
elsif public.ea_is_admin() and cls <> me.id then role_out := 'admin';
end if;
elsif me.role = 'teacher' then target := me.id;
else target := me.teacher_id;
end if;
if target is null then raise exception 'EA_NO_CLASS'; end if;
if exists (select 1 from public.chat_closed c where c.cls = target) then raise exception 'EA_CLOSED'; end if;
if not public.ea_can_mod(target) then
if exists (select 1 from public.class_settings where teacher_id = target and admins_only) then raise exception 'EA_ADMINS_ONLY'; end if;
if exists (select 1 from public.class_mutes where teacher_id = target and user_id = me.id and until > now()) then raise exception 'EA_MUTED'; end if;
end if;
pro := public.ea_is_pro_id(me.id);
msg := coalesce(trim(msg), '');
if length(msg) > (case when pro then 50000 else 10000 end) then raise exception 'EA_TOO_LONG'; end if;
d0 := (date_trunc('day', now() at time zone 'Europe/Istanbul')) at time zone 'Europe/Istanbul';
if not pro then
select count(*) into cm from public.class_messages where sender_id = me.id and created_at >= d0;
if cm >= 50 then raise exception 'EA_DAY_LIMIT'; end if;
end if;
if att is not null then
select count(*) into cf from public.class_messages where sender_id = me.id and created_at >= d0 and (has_img or file_name is not null);
if cf >= (case when pro then 45 else 10 end) then raise exception 'EA_FILE_LIMIT'; end if;
end if;
if msg = '' and att is null then raise exception 'EA_EMPTY'; end if;
if att is not null then
if att ~ '^data:image/(jpeg|png|webp);base64,' then
if length(att) > 700000 then raise exception 'EA_BAD_FILE'; end if;
is_img := true;
elsif att ~ '^data:[A-Za-z0-9.+-]+/[A-Za-z0-9.+-]+;base64,' then
if length(att) > 41000000 then raise exception 'EA_BAD_FILE'; end if;
fmime := lower(substring(att from '^data:([^;]+);'));
fname := left(regexp_replace(coalesce(nullif(trim(att_name), ''), 'dosya'), '[\\/<>:"|?*]', '_', 'g'), 120);
else raise exception 'EA_BAD_FILE';
end if;
end if;
if exists (select 1 from public.class_messages where sender_id = me.id and created_at > now() - interval '2 seconds') then raise exception 'EA_TOO_FAST'; end if;
insert into public.class_messages (teacher_id, sender_id, sender_name, sender_username, sender_role, body, has_img, file_name, file_mime) values (target, me.id, me.name, me.username, role_out, msg, is_img, fname, fmime) returning id into nid;
if att is not null then insert into public.class_images (msg_id, teacher_id, data, name, mime) values (nid, target, att, fname, coalesce(fmime, substring(att from '^data:([^;]+);'))); end if;
for u in select distinct p.id from public.profiles p where lower(p.username) in (select lower(m[1]) from regexp_matches(msg, '@([A-Za-z0-9._]{3,20})', 'g') as m) and p.id <> me.id and (p.id = target or p.teacher_id = target or public.ea_is_admin_id(p.id) or exists (select 1 from public.chat_group_members gm where gm.group_id = target and gm.user_id = p.id) or exists (select 1 from public.chat_groups g where g.id = target and g.owner_id = p.id)) loop
n := n + 1;
exit when n > 10;
insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (u.id, me.id, 'mention', me.username, me.name, left(msg, 80));
end loop;
return nid;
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
return query select p.id, p.username, p.name, case when p.id = cls then 'teacher' else p.role end, (select m.until from public.class_mutes m where m.teacher_id = cls and m.user_id = p.id and m.until > now()) from public.profiles p where p.id = cls or p.teacher_id = cls order by (p.id = cls) desc, p.name;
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
if t.teacher_id = cls then raise exception 'EA_ALREADY'; end if;
update public.profiles set teacher_id = cls where id = t.id;
insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (t.id, me.id, 'class_add', me.username, me.name, (select name from public.profiles where id = cls));
return t.name;
end $$;
create or replace function public.remove_class_member(cls uuid, uid uuid) returns void
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
begin
if not public.ea_can_mod(cls) then raise exception 'EA_NOT_ALLOWED'; end if;
if uid = cls then raise exception 'EA_NOT_ALLOWED'; end if;
delete from public.chat_group_members where group_id = cls and user_id = uid;
update public.profiles set teacher_id = null where id = uid and teacher_id = cls;
delete from public.class_mutes where teacher_id = cls and user_id = uid;
end $$;
create or replace function public.mute_class_member(cls uuid, uid uuid, minutes integer) returns void
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
begin
if not public.ea_can_mod(cls) then raise exception 'EA_NOT_ALLOWED'; end if;
if uid = cls or public.ea_is_admin_id(uid) or exists (select 1 from public.chat_groups where id = cls and owner_id = uid) then raise exception 'EA_NOT_ALLOWED'; end if;
if coalesce(minutes, 0) <= 0 then delete from public.class_mutes where teacher_id = cls and user_id = uid; return; end if;
if not (exists (select 1 from public.profiles where id = uid and teacher_id = cls) or exists (select 1 from public.chat_group_members where group_id = cls and user_id = uid)) then raise exception 'EA_NO_USER'; end if;
insert into public.class_mutes (teacher_id, user_id, until, by_id) values (cls, uid, now() + make_interval(mins => least(minutes, 10080)), auth.uid()) on conflict (teacher_id, user_id) do update set until = excluded.until, by_id = excluded.by_id;
end $$;
create or replace function public.pin_class_message(mid bigint, pin boolean) returns void
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare t uuid;
begin
select teacher_id into t from public.class_messages where id = mid;
if t is null then raise exception 'EA_NOT_FOUND'; end if;
if not public.ea_can_mod(t) then raise exception 'EA_NOT_ALLOWED'; end if;
update public.class_messages set pinned_at = case when pin then now() else null end, pinned_by = case when pin then auth.uid() else null end where id = mid;
end $$;
create or replace function public.delete_class_message(mid bigint) returns void
language plpgsql security definer set search_path = public as $$
declare m public.class_messages;
begin
select * into m from public.class_messages where id = mid;
if m.id is null then return; end if;
if m.sender_id = auth.uid() or m.teacher_id = auth.uid() or exists (select 1 from public.chat_groups g where g.id = m.teacher_id and g.owner_id = auth.uid()) then
delete from public.class_messages where id = mid;
elsif public.ea_is_admin() then
delete from public.class_messages where id = mid;
perform public.ea_log('msg_delete', m.sender_id, left(coalesce(m.body, ''), 120));
end if;
end $$;
select true as v30_kurulum_tamam;
