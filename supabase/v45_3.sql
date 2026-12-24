create or replace function public.edit_class_message(mid bigint, msg text) returns void
language plpgsql security definer set search_path = public as $$
declare m public.class_messages; me uuid := auth.uid(); t text := trim(coalesce(msg, ''));
begin
select * into m from public.class_messages where id = mid;
if me is null or m.id is null then raise exception 'EA_NOT_FOUND'; end if;
if m.poll or m.sender_role = 'bilge' then raise exception 'EA_NOT_ALLOWED'; end if;
if not public.ea_is_admin() then
if m.sender_id <> me or not public.ea_in_class(m.teacher_id) then raise exception 'EA_NOT_ALLOWED'; end if;
if exists (select 1 from public.bans b where b.user_id = me and b.until > now()) then raise exception 'EA_BANNED'; end if;
if not public.ea_can_mod(m.teacher_id) then
if exists (select 1 from public.class_settings c where c.teacher_id = m.teacher_id and c.admins_only) then raise exception 'EA_ADMINS_ONLY'; end if;
if exists (select 1 from public.class_mutes c where c.teacher_id = m.teacher_id and c.user_id = me and c.until > now()) then raise exception 'EA_MUTED'; end if;
end if;
end if;
if t = '' and not m.has_img and m.file_name is null then raise exception 'EA_EMPTY'; end if;
if length(t) > greatest(case when public.ea_any_admin_id(auth.uid()) then 10000 else 500 end, length(coalesce(m.body, ''))) then raise exception 'EA_TOO_LONG'; end if;
if t = coalesce(m.body, '') then return; end if;
update public.class_messages set body = t, edited_at = now(), edited_by = me where id = mid;
if m.sender_id <> me then perform public.ea_log('msg_edit', m.sender_id, left(coalesce(m.body, ''), 140) || ' -> ' || left(t, 140)); end if;
end $$;
create or replace function public.my_chat_quota() returns json
language plpgsql security definer set search_path = public as $$
declare pro boolean; d0 timestamptz; cm int; cf int; w int; t0 timestamptz; n1 int; me uuid := auth.uid();
begin
if me is null then return null; end if;
if public.ea_any_admin_id(me) then return json_build_object('pro', true, 'adm', true, 'msgs', 0, 'files', 0, 'msg_lim', null, 'file_lim', 100000, 'chars', 10000, 'words', 0, 'word_lim', null, 'min_msgs', 0, 'mutes', coalesce((select json_object_agg(m.grp, m.until) from public.chat_mute m where m.user_id = me and m.until > now()), '{}'::json)); end if;
pro := public.ea_is_pro_id(me);
d0 := (date_trunc('day', now() at time zone 'Europe/Istanbul')) at time zone 'Europe/Istanbul';
select count(*), count(*) filter (where has_img or file_name is not null) into cm, cf from public.class_messages where sender_id = me and sender_role <> 'bilge' and created_at >= d0;
select coalesce(sum(words), 0), min(at), count(*) filter (where at > now() - interval '1 minute') into w, t0, n1 from public.chat_usage where user_id = me and at > now() - interval '30 minutes';
return json_build_object('pro', pro, 'msgs', cm, 'files', cf, 'msg_lim', case when pro then null else 50 end, 'file_lim', case when pro then 45 else 10 end, 'chars', 500, 'words', w, 'word_lim', 300, 'words_at', t0 + interval '30 minutes', 'min_msgs', n1, 'min_lim', 10, 'ai', exists (select 1 from public.ea_flags where k = 'chat_ai' and at > now() - interval '1 day'), 'limit', (select json_build_object('until', l.until, 'closed', l.closed, 'reason', l.reason, 'vid', l.vid) from public.chat_limits l where l.user_id = me and l.until > now()), 'mutes', coalesce((select json_object_agg(m.grp, m.until) from public.chat_mute m where m.user_id = me and m.until > now()), '{}'::json));
end $$;
create or replace function public.chat_bilge(mid bigint, txt text) returns bigint
language plpgsql security definer set search_path = public as $$
declare m public.class_messages; me uuid := auth.uid(); nid bigint; n int;
begin
select * into m from public.class_messages where id = mid;
if me is null or m.id is null or m.sender_id <> me or m.sender_role = 'bilge' or not public.ea_in_class(m.teacher_id) or m.created_at < now() - interval '10 minutes' or m.body !~* '@bilge' then raise exception 'EA_NOT_ALLOWED'; end if;
perform pg_advisory_xact_lock(hashtext('bilge' || me::text));
if exists (select 1 from public.class_messages where reply_to = mid and sender_role = 'bilge') then raise exception 'EA_ALREADY'; end if;
select count(*) into n from public.class_messages where sender_id = me and sender_role = 'bilge' and created_at >= (date_trunc('day', now() at time zone 'Europe/Istanbul')) at time zone 'Europe/Istanbul';
if not public.ea_any_admin_id(me) and n >= (case when public.ea_is_pro_id(me) then 60 else 40 end) then raise exception 'EA_DAY_LIMIT'; end if;
txt := left(trim(coalesce(txt, '')), 1500);
if txt = '' then raise exception 'EA_EMPTY'; end if;
insert into public.class_messages (teacher_id, sender_id, sender_name, sender_username, sender_role, body, has_img, reply_to) values (m.teacher_id, me, 'Bilge', 'bilge', 'bilge', txt, false, mid) returning id into nid;
return nid;
end $$;
create or replace function public.poke(target text) returns text
language plpgsql security definer set search_path = public as $$
declare
me public.profiles;
t  public.profiles;
begin
select * into me from public.profiles where id = auth.uid();
if me.id is null then raise exception 'EA_NOT_LOGGED_IN'; end if;
select * into t from public.profiles where lower(username) = lower(trim(both '@ ' from target));
if t.id is null then raise exception 'EA_NO_USER'; end if;
if t.id = me.id then raise exception 'EA_SELF'; end if;
if not public.ea_any_admin_id(auth.uid()) and (exists (select 1 from public.pokes
where from_id = me.id and to_id = t.id
and created_at > now() - interval '2 minutes')) then
raise exception 'EA_TOO_SOON';
end if;
if not public.ea_any_admin_id(auth.uid()) and ((select count(*) from public.pokes
where from_id = me.id and created_at > now() - interval '1 hour') >= 30) then
raise exception 'EA_LIMIT';
end if;
insert into public.pokes (from_id, to_id, from_username, from_name)
values (me.id, t.id, me.username, me.name);
return t.name;
end $$;
create or replace function public.follow_request(target text) returns text
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare me public.profiles; t public.profiles; st text;
begin
select * into me from public.profiles where id = auth.uid();
if me.id is null then raise exception 'EA_NOT_LOGGED_IN'; end if;
select * into t from public.profiles where lower(username) = lower(trim(both '@ ' from target));
if t.id is null then raise exception 'EA_NO_USER'; end if;
if t.id = me.id then raise exception 'EA_SELF'; end if;
select status into st from public.follows where follower = me.id and followee = t.id;
if st is not null then return st; end if;
if not public.ea_any_admin_id(auth.uid()) and ((select count(*) from public.follows where follower = me.id and created_at > now() - interval '1 hour') >= 60) then raise exception 'EA_LIMIT'; end if;
insert into public.follows (follower, followee, status) values (me.id, t.id, 'pending');
insert into public.notifs (to_id, from_id, kind, from_username, from_name) values (t.id, me.id, 'follow_req', me.username, me.name);
return 'pending';
end $$;
create or replace function public.game_invite(target text, game text default 'duel') returns uuid
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare me public.profiles; t public.profiles; rid uuid;
begin
select * into me from public.profiles where id = auth.uid();
if me.id is null then raise exception 'EA_NOT_LOGGED_IN'; end if;
select * into t from public.profiles where lower(username) = lower(trim(both '@ ' from target));
if t.id is null then raise exception 'EA_NO_USER'; end if;
if t.id = me.id then raise exception 'EA_SELF'; end if;
if not exists (select 1 from public.follows where status = 'accepted' and ((follower = me.id and followee = t.id) or (follower = t.id and followee = me.id))) then raise exception 'EA_NOT_FRIENDS'; end if;
if not public.ea_any_admin_id(auth.uid()) and (exists (select 1 from public.game_rooms where host = me.id and created_at > now() - interval '15 seconds')) then raise exception 'EA_TOO_SOON'; end if;
update public.game_rooms set status = 'declined' where host = me.id and status = 'invited';
insert into public.game_rooms (host, guest, game, seed) values (me.id, t.id, 'duel', floor(random() * 2000000000)::int) returning id into rid;
insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (t.id, me.id, 'game_inv', me.username, me.name, rid::text);
return rid;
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
if not public.ea_any_admin_id(auth.uid()) and (select count(*) from public.chat_groups where owner_id = me.id) >= 30 then raise exception 'EA_LIMIT'; end if;
if exists (select 1 from public.chat_groups where owner_id = me.id and created_at > now() - interval '5 seconds') then raise exception 'EA_TOO_FAST'; end if;
insert into public.chat_groups (owner_id, name, code) values (me.id, gname, public.ea_new_code()) returning id into gid;
insert into public.class_settings (teacher_id, gname, updated_at) values (gid, gname, now()) on conflict (teacher_id) do update set gname = excluded.gname;
return gid;
end $$;
create or replace function public.ea_got(me uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
if me is null then return; end if;
insert into public.chat_reads (grp, user_id, kind, upto)
select x.g, me, 1, x.m from (
select a.g, (select max(c.id) from public.class_messages c where c.teacher_id = a.g) as m from (
select p.id as g from public.profiles p where p.id = me and p.role = 'teacher'
union select p.teacher_id from public.profiles p where p.id = me and p.teacher_id is not null
union select cg.id from public.chat_groups cg where cg.owner_id = me
union select gm.group_id from public.chat_group_members gm where gm.user_id = me) a) x
where x.m is not null and x.m > coalesce((select max(r.upto) from public.chat_reads r where r.grp = x.g and r.user_id = me), 0)
on conflict do nothing;
end $$;
create or replace function public.chat_got_push(ep text) returns void
language plpgsql security definer set search_path = public as $$
begin
if ep is null or length(ep) < 40 or length(ep) > 2000 then return; end if;
perform public.ea_got((select s.user_id from public.push_subs s where s.endpoint = ep));
end $$;
revoke all on function public.ea_got(uuid) from public, anon, authenticated;
revoke all on function public.chat_got_push(text) from public;
grant execute on function public.chat_got_push(text) to anon, authenticated;
create or replace function public.mod_msg_check(mid bigint) returns json
language sql stable security definer set search_path = public as $$
select json_build_object('uid', m.sender_id, 'g', m.teacher_id, 'body', m.body, 'need', not coalesce(public.ea_any_admin_id(m.sender_id), false) and m.sender_role <> 'bilge' and not m.poll and length(coalesce(m.body, '')) > 1 and not exists (select 1 from public.chat_pass p where p.user_id = m.sender_id and p.h = md5(m.body) and p.at > now() - interval '10 minutes')) from public.class_messages m where m.id = mid and m.created_at > now() - interval '10 minutes';
$$;
create or replace function public.mod_ai_state(uid uuid, txt text, k text, s int, g uuid) returns json
language plpgsql security definer set search_path = public as $$
begin
insert into public.ea_flags (k, at) values ('chat_ai', now()) on conflict on constraint ea_flags_pkey do update set at = now();
if k is null or coalesce(public.ea_any_admin_id(uid), false) then
insert into public.chat_pass (user_id, h) values (uid, md5(coalesce(txt, ''))) on conflict (user_id, h) do update set at = now();
return '{"ok":true}'::json;
end if;
return public.ea_mod_hit(uid, g, k, s, txt, 'yapay zeka', not public.ea_mod_report(txt));
end $$;
select true as v45_parca_3_tamam;
