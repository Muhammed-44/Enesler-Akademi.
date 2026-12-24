create or replace function public.my_chat_quota() returns json
language plpgsql security definer set search_path = public as $$
declare pro boolean; d0 timestamptz; cm int; cf int; w int; t0 timestamptz; n1 int; me uuid := auth.uid();
begin
if me is null then return null; end if;
pro := public.ea_is_pro_id(me);
d0 := (date_trunc('day', now() at time zone 'Europe/Istanbul')) at time zone 'Europe/Istanbul';
select count(*), count(*) filter (where has_img or file_name is not null) into cm, cf from public.class_messages where sender_id = me and sender_role <> 'bilge' and created_at >= d0;
select coalesce(sum(words), 0), min(at), count(*) filter (where at > now() - interval '1 minute') into w, t0, n1 from public.chat_usage where user_id = me and at > now() - interval '30 minutes';
return json_build_object('pro', pro, 'msgs', cm, 'files', cf, 'msg_lim', case when pro then null else 50 end, 'file_lim', case when pro then 45 else 10 end, 'chars', 500, 'words', w, 'word_lim', 300, 'words_at', t0 + interval '30 minutes', 'min_msgs', n1, 'min_lim', 10, 'ai', exists (select 1 from public.ea_flags where k = 'chat_ai' and at > now() - interval '1 day'), 'limit', (select json_build_object('until', l.until, 'closed', l.closed, 'reason', l.reason, 'vid', l.vid) from public.chat_limits l where l.user_id = me and l.until > now()), 'mutes', coalesce((select json_object_agg(m.grp, m.until) from public.chat_mute m where m.user_id = me and m.until > now()), '{}'::json));
end $$;
create or replace function public.set_chat_mute(g uuid, mins int) returns void
language plpgsql security definer set search_path = public as $$
begin
if not public.ea_in_class(g) then raise exception 'EA_NOT_ALLOWED'; end if;
if coalesce(mins, 0) = 0 then delete from public.chat_mute where grp = g and user_id = auth.uid(); return; end if;
insert into public.chat_mute (grp, user_id, until) values (g, auth.uid(), case when mins < 0 then timestamptz '2999-01-01' else now() + make_interval(mins => least(mins, 525600)) end) on conflict (grp, user_id) do update set until = excluded.until;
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
if n >= (case when public.ea_is_pro_id(me) then 60 else 40 end) then raise exception 'EA_DAY_LIMIT'; end if;
txt := left(trim(coalesce(txt, '')), 1500);
if txt = '' then raise exception 'EA_EMPTY'; end if;
insert into public.class_messages (teacher_id, sender_id, sender_name, sender_username, sender_role, body, has_img, reply_to) values (m.teacher_id, me, 'Bilge', 'bilge', 'bilge', txt, false, mid) returning id into nid;
return nid;
end $$;
create or replace function public.my_chat_mod() returns json
language sql stable security definer set search_path = public as $$
select coalesce(json_agg(json_build_object('id', x.id, 'kind', x.kind, 'body', x.body, 'mins', x.mins, 'status', x.status, 'appeal', x.appeal, 'note', x.note, 'at', x.created_at, 'src', x.src) order by x.id desc), '[]'::json) from (select * from public.chat_mod where user_id = auth.uid() and kind <> 'destek' order by id desc limit 30) x;
$$;
create or replace function public.chat_appeal(vid bigint, note text) returns void
language plpgsql security definer set search_path = public as $$
declare v public.chat_mod; a record;
begin
select * into v from public.chat_mod where id = vid and user_id = auth.uid();
if v.id is null then raise exception 'EA_NOT_FOUND'; end if;
if v.appeal is not null or v.status in ('onay', 'iptal') then raise exception 'EA_ALREADY'; end if;
note := left(trim(coalesce(note, '')), 400);
if length(note) < 5 then raise exception 'EA_EMPTY'; end if;
update public.chat_mod set appeal = chat_appeal.note, appeal_at = now(), status = 'itiraz' where id = vid;
for a in select p.id from public.profiles p where public.ea_any_admin_id(p.id) and p.id <> v.user_id limit 20 loop
insert into public.notifs (to_id, from_id, kind, extra) values (a.id, null, 'mod_review', 'itiraz');
end loop;
perform public.ea_push_call('{"action":"sys"}'::jsonb);
end $$;
create or replace function public.admin_chat_mod(flt text default 'bekleyen', uid uuid default null, off int default 0) returns json
language plpgsql stable security definer set search_path = public as $$
begin
if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
return json_build_object('wait', (select count(*) from public.chat_mod where status in ('inceleme', 'itiraz')), 'limits', (select count(*) from public.chat_limits where until > now()), 'rows', coalesce((select json_agg(json_build_object('id', x.id, 'uid', x.user_id, 'name', p.name, 'username', p.username, 'kind', x.kind, 'sev', x.sev, 'src', x.src, 'penal', x.penal, 'body', x.body, 'mins', x.mins, 'status', x.status, 'appeal', x.appeal, 'note', x.note, 'at', x.created_at, 'n', (select count(*) from public.chat_mod c where c.user_id = x.user_id and c.status <> 'iptal' and c.penal), 'until', l.until, 'closed', l.closed, 'grp', coalesce((select s.gname from public.class_settings s where s.teacher_id = x.grp), (select g.name from public.chat_groups g where g.id = x.grp), (select t.name from public.profiles t where t.id = x.grp))) order by (x.sev >= 3 and x.status in ('inceleme', 'itiraz')) desc, x.id desc) from (select * from public.chat_mod c where (admin_chat_mod.uid is null or c.user_id = admin_chat_mod.uid) and (flt = 'hepsi' or flt = 'bekleyen' and c.status in ('inceleme', 'itiraz') or flt = 'itiraz' and c.appeal is not null or flt = 'kisitli' and exists (select 1 from public.chat_limits q where q.user_id = c.user_id and q.until > now())) order by c.id desc limit 30 offset greatest(off, 0)) x join public.profiles p on p.id = x.user_id left join public.chat_limits l on l.user_id = x.user_id and l.until > now()), '[]'::json));
end $$;
create or replace function public.admin_chat_act(act text, uid uuid, vid bigint default null, mins int default 60, note text default null) returns void
language plpgsql security definer set search_path = public as $$
declare v public.chat_mod;
begin
if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
if uid is null or uid = auth.uid() or (public.ea_any_admin_id(uid) and not public.ea_is_super()) then raise exception 'EA_NOT_ALLOWED'; end if;
note := nullif(left(trim(coalesce(note, '')), 200), '');
if vid is not null then
select * into v from public.chat_mod where id = vid and user_id = uid;
if v.id is null then raise exception 'EA_NOT_FOUND'; end if;
end if;
if act in ('onay', 'iptal') then
if v.id is null then raise exception 'EA_NOT_FOUND'; end if;
update public.chat_mod set status = act, by_id = auth.uid(), decided_at = now(), note = admin_chat_act.note where id = vid;
if act = 'iptal' then delete from public.chat_limits l where l.user_id = uid and l.vid = admin_chat_act.vid and l.by_id is null; end if;
if v.kind <> 'destek' then perform public.ea_mod_notify(uid, case act when 'iptal' then 'mod_iptal' else 'mod_onay' end, note); end if;
elsif act = 'uyar' then perform public.ea_mod_notify(uid, 'mod_uyari', note);
elsif act in ('kisitla', 'kapat') then
insert into public.chat_limits (user_id, until, closed, reason, by_id) values (uid, case when act = 'kapat' then timestamptz '2999-01-01' else now() + make_interval(mins => least(greatest(mins, 1), 525600)) end, act = 'kapat', coalesce(note, 'yonetici'), auth.uid()) on conflict (user_id) do update set until = excluded.until, closed = excluded.closed, reason = excluded.reason, by_id = excluded.by_id, vid = null, created_at = now();
perform public.ea_mod_notify(uid, 'mod_kisit', note);
elsif act = 'ac' then
delete from public.chat_limits where user_id = uid;
perform public.ea_mod_notify(uid, 'mod_ac', note);
else raise exception 'EA_BAD';
end if;
perform public.ea_log('sohbet_' || act, uid, coalesce(note, ''));
end $$;
create or replace function public.mod_ai_state(uid uuid, txt text, k text, s int, g uuid) returns json
language plpgsql security definer set search_path = public as $$
begin
insert into public.ea_flags (k, at) values ('chat_ai', now()) on conflict on constraint ea_flags_pkey do update set at = now();
if k is null then
insert into public.chat_pass (user_id, h) values (uid, md5(coalesce(txt, ''))) on conflict (user_id, h) do update set at = now();
return '{"ok":true}'::json;
end if;
return public.ea_mod_hit(uid, g, k, s, txt, 'yapay zeka', not public.ea_mod_report(txt));
end $$;
create or replace function public.mod_ai_off() returns void
language sql security definer set search_path = public as $$
delete from public.ea_flags where k = 'chat_ai';
$$;
create or replace function public.mod_msg_check(mid bigint) returns json
language sql stable security definer set search_path = public as $$
select json_build_object('uid', m.sender_id, 'g', m.teacher_id, 'body', m.body, 'need', m.sender_role <> 'bilge' and not m.poll and length(coalesce(m.body, '')) > 1 and not exists (select 1 from public.chat_pass p where p.user_id = m.sender_id and p.h = md5(m.body) and p.at > now() - interval '10 minutes')) from public.class_messages m where m.id = mid and m.created_at > now() - interval '10 minutes';
$$;
create or replace function public.mod_msg_remove(mid bigint, k text, s int) returns void
language plpgsql security definer set search_path = public as $$
declare m public.class_messages;
begin
delete from public.class_messages where id = mid returning * into m;
if m.id is not null then perform public.ea_mod_hit(m.sender_id, m.teacher_id, k, s, m.body, 'yapay zeka', not public.ea_mod_report(m.body)); perform public.ea_mod_notify(m.sender_id, 'mod_sil', k); end if;
end $$;
create or replace function public.chat_push_list(mid bigint) returns json
language plpgsql security definer set search_path = public as $$
declare m public.class_messages; n int; gn text;
begin
select * into m from public.class_messages where id = mid and created_at > now() - interval '10 minutes';
if m.id is null then return null; end if;
insert into public.chat_pushed (mid) values (chat_push_list.mid) on conflict do nothing;
get diagnostics n = row_count;
if n = 0 or exists (select 1 from public.chat_closed c where c.cls = m.teacher_id) then return null; end if;
gn := coalesce((select gname from public.class_settings where teacher_id = m.teacher_id), (select name from public.chat_groups where id = m.teacher_id), (select name || U&' s\0131n\0131f\0131' from public.profiles where id = m.teacher_id));
return json_build_object('g', m.teacher_id, 'title', gn, 'from', m.sender_name, 'body', left(m.body, 160), 'img', m.has_img, 'file', m.file_name, 'subs', coalesce((select json_agg(json_build_object('id', s.id, 'endpoint', s.endpoint, 'p256dh', s.p256dh, 'auth', s.auth)) from public.push_subs s where s.user_id in (select public.ea_chat_people(m.teacher_id)) and s.user_id <> m.sender_id and not exists (select 1 from public.chat_mute c where c.grp = m.teacher_id and c.user_id = s.user_id and c.until > now() and not (m.sender_role in ('teacher', 'admin') and m.body ~* '@herkes')) and not exists (select 1 from public.chat_reads r where r.grp = m.teacher_id and r.user_id = s.user_id and r.kind = 2 and r.upto >= m.id) and not exists (select 1 from public.profiles p where p.id = s.user_id and m.sender_role <> 'bilge' and m.body ~* ('@' || replace(p.username, '.', '\.') || '($|[^a-z0-9._])'))), '[]'::json));
end $$;
create or replace function public.ea_chat_shut() returns boolean
language sql stable security definer set search_path = public as $$
select exists (select 1 from public.chat_limits where user_id = auth.uid() and closed and until > now());
$$;
revoke all on function public.ea_chat_shut() from public, anon;
grant execute on function public.ea_chat_shut() to authenticated;
drop policy if exists class_messages_shut on public.class_messages;
create policy class_messages_shut on public.class_messages as restrictive for select to authenticated using (not public.ea_chat_shut());
do $$
begin
if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'notifs') then alter publication supabase_realtime add table public.notifs; end if;
exception when others then null;
end $$;
revoke all on function public.my_chat_quota() from public, anon;
revoke all on function public.set_chat_mute(uuid, int) from public, anon;
revoke all on function public.chat_bilge(bigint, text) from public, anon;
revoke all on function public.my_chat_mod() from public, anon;
revoke all on function public.chat_appeal(bigint, text) from public, anon;
revoke all on function public.admin_chat_mod(text, uuid, int) from public, anon;
revoke all on function public.admin_chat_act(text, uuid, bigint, int, text) from public, anon;
grant execute on function public.my_chat_quota() to authenticated;
grant execute on function public.set_chat_mute(uuid, int) to authenticated;
grant execute on function public.chat_bilge(bigint, text) to authenticated;
grant execute on function public.my_chat_mod() to authenticated;
grant execute on function public.chat_appeal(bigint, text) to authenticated;
grant execute on function public.admin_chat_mod(text, uuid, int) to authenticated;
grant execute on function public.admin_chat_act(text, uuid, bigint, int, text) to authenticated;
revoke all on function public.mod_ai_state(uuid, text, text, int, uuid) from public, anon, authenticated;
revoke all on function public.mod_ai_off() from public, anon, authenticated;
revoke all on function public.mod_msg_check(bigint) from public, anon, authenticated;
revoke all on function public.mod_msg_remove(bigint, text, int) from public, anon, authenticated;
revoke all on function public.chat_push_list(bigint) from public, anon, authenticated;
grant execute on function public.mod_ai_state(uuid, text, text, int, uuid) to service_role;
grant execute on function public.mod_ai_off() to service_role;
grant execute on function public.mod_msg_check(bigint) to service_role;
grant execute on function public.mod_msg_remove(bigint, text, int) to service_role;
grant execute on function public.chat_push_list(bigint) to service_role;
select true as v42c_kurulum_tamam;
