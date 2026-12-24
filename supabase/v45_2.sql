create table if not exists public.chat_clears (user_id uuid not null references public.profiles(id) on delete cascade, grp uuid not null, upto bigint not null, at timestamptz not null default now(), primary key (user_id, grp));
alter table public.chat_clears enable row level security;
revoke all on public.chat_clears from anon, authenticated;
alter table public.class_settings add column if not exists ttl integer;
alter table public.class_messages add column if not exists expires_at timestamptz;
create index if not exists class_messages_exp_idx on public.class_messages (expires_at) where expires_at is not null;
create or replace function public.ea_msg_ttl() returns trigger
language plpgsql security definer set search_path = public as $$
declare s integer;
begin
select ttl into s from public.class_settings where teacher_id = new.teacher_id;
new.expires_at := case when s > 0 then now() + make_interval(secs => s) end;
return new;
end $$;
drop trigger if exists ea_msg_ttl on public.class_messages;
create trigger ea_msg_ttl before insert on public.class_messages for each row execute function public.ea_msg_ttl();
drop policy if exists class_messages_ttl on public.class_messages;
create policy class_messages_ttl on public.class_messages as restrictive for select to authenticated using (expires_at is null or expires_at > now());
drop policy if exists class_images_ttl on public.class_images;
create or replace function public.ea_msg_gone(mid bigint) returns boolean
language sql stable security definer set search_path = public as $$
select exists (select 1 from public.class_messages m where m.id = mid and m.expires_at <= now());
$$;
drop policy if exists class_images_ttl on public.class_images;
create policy class_images_ttl on public.class_images as restrictive for select to authenticated using (not public.ea_msg_gone(msg_id));
create or replace function public.chat_state() returns json
language plpgsql security definer set search_path = public as $$
begin
if auth.uid() is null then raise exception 'EA_AUTH'; end if;
delete from public.class_messages where expires_at < now();
return json_build_object('clears', coalesce((select json_object_agg(c.grp, c.upto) from public.chat_clears c where c.user_id = auth.uid()), '{}'::json));
end $$;
create or replace function public.chat_clear(g uuid) returns bigint
language plpgsql security definer set search_path = public as $$
declare n bigint;
begin
if not public.ea_in_class(g) then raise exception 'EA_NOT_ALLOWED'; end if;
select coalesce(max(id), 0) into n from public.class_messages where teacher_id = g;
insert into public.chat_clears (user_id, grp, upto) values (auth.uid(), g, n) on conflict (user_id, grp) do update set upto = greatest(public.chat_clears.upto, excluded.upto), at = now();
return n;
end $$;
create or replace function public.set_chat_ttl(g uuid, secs integer) returns void
language plpgsql security definer set search_path = public as $$
begin
if not public.ea_can_mod(g) then raise exception 'EA_NOT_ALLOWED'; end if;
if coalesce(secs, 0) not in (0, 86400, 604800, 7776000) then raise exception 'EA_BAD'; end if;
insert into public.class_settings (teacher_id, ttl, updated_at) values (g, nullif(secs, 0), now()) on conflict (teacher_id) do update set ttl = excluded.ttl, updated_at = now();
end $$;
revoke all on function public.ea_msg_ttl() from public, anon, authenticated;
revoke all on function public.ea_msg_gone(bigint) from public, anon;
revoke all on function public.chat_state() from public, anon;
revoke all on function public.chat_clear(uuid) from public, anon;
revoke all on function public.set_chat_ttl(uuid, integer) from public, anon;
grant execute on function public.ea_msg_gone(bigint) to authenticated;
grant execute on function public.chat_state() to authenticated;
grant execute on function public.chat_clear(uuid) to authenticated;
grant execute on function public.set_chat_ttl(uuid, integer) to authenticated;
create or replace function public.ea_fold(t text) returns text
language sql immutable set search_path = public as $$
select lower(translate(coalesce(t, ''), U&'\0131\0130\00e7\00c7\011f\011e\015f\015e\00f6\00d6\00fc\00dc\00e2\00c2\00ee\00ce\00fb\00db', 'iiccggssoouuaaiiuu'));
$$;
create or replace function public.find_members(cls uuid, q text) returns json
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_variable
declare f text; grp boolean;
begin
if not public.ea_can_mod(cls) then raise exception 'EA_NOT_ALLOWED'; end if;
f := public.ea_fold(trim(both '@ ' from q));
if length(f) < 2 then return '[]'::json; end if;
grp := exists (select 1 from public.chat_groups g where g.id = cls);
return coalesce((select json_agg(r) from (
select p.id, p.username, case when position('@' in coalesce(p.name, '')) > 0 then null else p.name end as name, p.role,
(p.id = cls or p.teacher_id = cls or exists (select 1 from public.chat_group_members m where m.group_id = cls and m.user_id = p.id) or exists (select 1 from public.chat_groups g where g.id = cls and g.owner_id = p.id)) is true as member,
(select t.name from public.profiles t where t.id = p.teacher_id) as teacher
from public.profiles p
where p.username is not null and (grp or p.role <> 'teacher') and (position(f in public.ea_fold(p.username)) > 0 or (position('@' in coalesce(p.name, '')) = 0 and position(f in public.ea_fold(p.name)) > 0))
order by (public.ea_fold(p.username) = f) desc, (left(public.ea_fold(p.username), length(f)) = f or left(public.ea_fold(p.name), length(f)) = f) desc, p.name, p.username
limit 20) r), '[]'::json);
end $$;
revoke all on function public.ea_fold(text) from public, anon;
revoke all on function public.find_members(uuid, text) from public, anon;
grant execute on function public.ea_fold(text) to authenticated;
grant execute on function public.find_members(uuid, text) to authenticated;
create or replace function public.ea_chat_gate(uid uuid, msg text) returns json
language plpgsql stable security definer set search_path = public as $$
declare l public.chat_limits; w int := public.ea_words(msg); used int; n1 int; t0 timestamptz; dup int; hh text := md5(public.ea_mod_norm(msg)); c int;
begin
if public.ea_any_admin_id(uid) then return json_build_object('ok', true, 'adm', true); end if;
select * into l from public.chat_limits where user_id = uid and until > now();
if l.user_id is not null then return json_build_object('ok', false, 'kind', 'kisit', 'until', l.until, 'closed', l.closed, 'reason', l.reason, 'vid', l.vid); end if;
if length(coalesce(msg, '')) > 500 then return json_build_object('ok', false, 'kind', 'uzun'); end if;
select coalesce(sum(words), 0), min(at), count(*) filter (where at > now() - interval '1 minute') into used, t0, n1 from public.chat_usage where user_id = uid and at > now() - interval '30 minutes';
if n1 >= 10 then return json_build_object('ok', false, 'kind', 'hiz', 'until', (select min(x.at) + interval '1 minute' from public.chat_usage x where x.user_id = uid and x.at > now() - interval '1 minute')); end if;
if used + w > 300 then return json_build_object('ok', false, 'kind', 'kelime', 'left', greatest(0, 300 - used), 'until', (select z.at + interval '30 minutes' from (select y.at, sum(y.words) over (order by y.at) as s from public.chat_usage y where y.user_id = uid and y.at > now() - interval '30 minutes') z where used - z.s + least(w, 300) <= 300 order by z.at limit 1)); end if;
c := length(trim(coalesce(msg, '')));
if c > 0 then
select count(*) into dup from public.chat_usage where user_id = uid and h = hh and at > now() - (case when c <= 15 then interval '2 minutes' else interval '10 minutes' end);
if dup >= (case when c <= 15 then 4 else 2 end) then return json_build_object('ok', false, 'kind', 'spam'); end if;
end if;
return json_build_object('ok', true, 'words_left', 300 - used - w, 'msgs_left', 9 - n1);
end $$;
create or replace function public.chat_check(g uuid, msg text, extra text default '') returns json
language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); r json; s record; tr boolean; full_t text := trim(coalesce(msg, '') || ' ' || coalesce(extra, ''));
begin
if me is null or not public.ea_in_class(g) then raise exception 'EA_NOT_ALLOWED'; end if;
if public.ea_any_admin_id(me) then return json_build_object('ok', true, 'adm', true); end if;
r := public.ea_chat_gate(me, msg);
if public.ea_mod_crisis(full_t) then
if not exists (select 1 from public.chat_mod c where c.user_id = me and c.kind = 'destek' and c.created_at > now() - interval '1 hour') then perform public.ea_mod_hit(me, g, 'destek', 1, full_t, 'kural', false); end if;
r := (r::jsonb || '{"destek":true}'::jsonb)::json;
end if;
if r->>'kind' = 'spam' then return public.ea_mod_hit(me, g, 'spam', 1, msg, 'kural', true); end if;
if not (r->>'ok')::boolean then return r; end if;
tr := public.ea_can_mod(g) or exists (select 1 from public.profiles p where p.id = me and p.role = 'teacher');
select * into s from public.ea_mod_scan(msg, tr);
if s.kind is null then select * into s from public.ea_mod_scan(extra, true); end if;
if s.kind = 'argo' then return json_build_object('ok', false, 'kind', 'argo'); end if;
if s.kind is not null then return public.ea_mod_hit(me, g, s.kind, s.sev, full_t, 'kural', not public.ea_mod_report(full_t)); end if;
return r;
end $$;
create or replace function public.ea_chat_guard() returns trigger
language plpgsql security definer set search_path = public as $$
declare r json; s record; tr boolean;
begin
if tg_op = 'UPDATE' then
if new.body is not distinct from old.body then return new; end if;
end if;
if new.sender_role = 'bilge' then
select * into s from public.ea_mod_scan(new.body, false);
if s.kind is not null then raise exception 'EA_MOD:%', s.kind; end if;
return new;
end if;
if public.ea_any_admin_id(auth.uid()) then return new; end if;
tr := public.ea_can_mod(new.teacher_id) or exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'teacher');
if tg_op = 'INSERT' then
perform pg_advisory_xact_lock(hashtext('chat' || new.sender_id::text));
r := public.ea_chat_gate(new.sender_id, new.body);
if not (r->>'ok')::boolean then raise exception 'EA_GATE:%', r->>'kind'; end if;
elsif exists (select 1 from public.chat_limits l where l.user_id = auth.uid() and l.until > now()) then raise exception 'EA_GATE:kisit';
end if;
select * into s from public.ea_mod_scan(new.body, tr);
if s.kind is null then select * into s from public.ea_mod_scan(new.file_name, true); end if;
if s.kind is not null then raise exception 'EA_MOD:%', s.kind; end if;
if tg_op = 'INSERT' then insert into public.chat_usage (user_id, grp, words, h, len) values (new.sender_id, new.teacher_id, public.ea_words(new.body), md5(public.ea_mod_norm(new.body)), length(coalesce(new.body, ''))); end if;
return new;
end $$;
create or replace function public.ea_chat_guard2() returns trigger
language plpgsql security definer set search_path = public as $$
declare t text; s record;
begin
if public.ea_any_admin_id(auth.uid()) then return new; end if;
t := case tg_table_name when 'class_polls' then to_jsonb(new)->>'question' || ' ' || (to_jsonb(new)->>'options') when 'class_settings' then coalesce(to_jsonb(new)->>'gname', '') || ' ' || coalesce(to_jsonb(new)->>'gdesc', '') else to_jsonb(new)->>'name' end;
select * into s from public.ea_mod_scan(t, true);
if s.kind is not null then raise exception 'EA_MOD:%', s.kind; end if;
return new;
end $$;
create or replace function public.send_class_message3(msg text, att text default null, att_name text default null, cls uuid default null) returns bigint
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare me public.profiles; target uuid; nid bigint; role_out text; is_img boolean := false; fmime text; fname text; u record; n int := 0; pro boolean; d0 timestamptz; cm int; cf int; adm boolean := public.ea_any_admin_id(auth.uid());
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
if length(msg) > (case when adm then 10000 else 500 end) then raise exception 'EA_TOO_LONG'; end if;
d0 := (date_trunc('day', now() at time zone 'Europe/Istanbul')) at time zone 'Europe/Istanbul';
if not pro and not adm then
select count(*) into cm from public.class_messages where sender_id = me.id and sender_role <> 'bilge' and created_at >= d0;
if cm >= 50 then raise exception 'EA_DAY_LIMIT'; end if;
end if;
if att is not null and not adm then
select count(*) into cf from public.class_messages where sender_id = me.id and sender_role <> 'bilge' and created_at >= d0 and (has_img or file_name is not null);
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
insert into public.class_messages (teacher_id, sender_id, sender_name, sender_username, sender_role, body, has_img, file_name, file_mime) values (target, me.id, me.name, me.username, role_out, msg, is_img, fname, fmime) returning id into nid;
if att is not null then insert into public.class_images (msg_id, teacher_id, data, name, mime) values (nid, target, att, fname, coalesce(fmime, substring(att from '^data:([^;]+);'))); end if;
for u in select distinct p.id from public.profiles p where lower(p.username) in (select lower(m[1]) from regexp_matches(msg, '@([A-Za-z0-9._]{3,20})', 'g') as m) and p.id <> me.id and (p.id = target or p.teacher_id = target or public.ea_is_admin_id(p.id) or exists (select 1 from public.chat_group_members gm where gm.group_id = target and gm.user_id = p.id) or exists (select 1 from public.chat_groups g where g.id = target and g.owner_id = p.id)) loop
n := n + 1;
exit when n > 10;
insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (u.id, me.id, 'mention', me.username, me.name, left(msg, 80));
end loop;
return nid;
end $$;
select true as v45_parca_2_tamam;
