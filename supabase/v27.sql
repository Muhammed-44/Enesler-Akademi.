create index if not exists class_messages_sender_day_idx on public.class_messages (sender_id, created_at);
alter table public.class_messages drop constraint if exists class_messages_body_check;
alter table public.class_messages add constraint class_messages_body_check check (length(body) <= 50000) not valid;
create or replace function public.send_class_message3(msg text, att text default null, att_name text default null, cls uuid default null) returns bigint
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare me public.profiles; target uuid; nid bigint; role_out text; is_img boolean := false; fmime text; fname text; u record; n int := 0; pro boolean; d0 timestamptz; cm int; cf int;
begin
select * into me from public.profiles where id = auth.uid();
if me.id is null then raise exception 'EA_NO_PROFILE'; end if;
if exists (select 1 from public.bans where user_id = me.id and until > now()) then raise exception 'EA_BANNED'; end if;
role_out := me.role;
if cls is not null and public.ea_is_admin() then
if not exists (select 1 from public.profiles where id = cls and role = 'teacher') then raise exception 'EA_NO_CLASS'; end if;
target := cls;
if cls <> me.id then role_out := 'admin'; end if;
elsif me.role = 'teacher' then target := me.id;
else target := me.teacher_id;
end if;
if target is null then raise exception 'EA_NO_CLASS'; end if;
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
for u in select distinct p.id from public.profiles p where lower(p.username) in (select lower(m[1]) from regexp_matches(msg, '@([A-Za-z0-9._]{3,20})', 'g') as m) and p.id <> me.id and (p.id = target or p.teacher_id = target or public.ea_is_admin_id(p.id)) loop
n := n + 1;
exit when n > 10;
insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (u.id, me.id, 'mention', me.username, me.name, left(msg, 80));
end loop;
return nid;
end $$;
create or replace function public.my_chat_quota() returns json
language plpgsql security definer set search_path = public as $$
declare pro boolean; d0 timestamptz; cm int; cf int;
begin
if auth.uid() is null then return null; end if;
pro := public.ea_is_pro_id(auth.uid());
d0 := (date_trunc('day', now() at time zone 'Europe/Istanbul')) at time zone 'Europe/Istanbul';
select count(*), count(*) filter (where has_img or file_name is not null) into cm, cf from public.class_messages where sender_id = auth.uid() and created_at >= d0;
return json_build_object('pro', pro, 'msgs', cm, 'files', cf, 'msg_lim', case when pro then null else 50 end, 'file_lim', case when pro then 45 else 10 end, 'chars', case when pro then 50000 else 10000 end);
end $$;
revoke all on function public.my_chat_quota() from public, anon;
grant execute on function public.my_chat_quota() to authenticated;
select true as v27_kurulum_tamam;
