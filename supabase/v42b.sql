alter table public.class_settings add column if not exists gdesc text;
alter table public.class_settings drop constraint if exists class_settings_gdesc_check;
alter table public.class_settings add constraint class_settings_gdesc_check check (gdesc is null or length(gdesc) <= 300);
create or replace function public.set_class_desc(cls uuid, d text) returns void
language plpgsql security definer set search_path = public as $$
begin
if not public.ea_can_mod(cls) then raise exception 'EA_NOT_ALLOWED'; end if;
insert into public.class_settings (teacher_id, gdesc, updated_at) values (cls, nullif(left(trim(coalesce(d, '')), 300), ''), now()) on conflict (teacher_id) do update set gdesc = excluded.gdesc, updated_at = now();
end $$;
revoke all on function public.set_class_desc(uuid, text) from public, anon;
grant execute on function public.set_class_desc(uuid, text) to authenticated;
create table if not exists public.chat_mod (id bigint generated always as identity primary key, user_id uuid not null references public.profiles(id) on delete cascade, grp uuid, kind text not null, sev smallint not null default 1, src text not null default 'kural', penal boolean not null default true, body text not null default '', mins int not null default 0, status text not null default 'kayit' check (status in ('kayit', 'inceleme', 'itiraz', 'onay', 'iptal')), appeal text, appeal_at timestamptz, by_id uuid, decided_at timestamptz, note text, created_at timestamptz not null default now());
create index if not exists chat_mod_user_idx on public.chat_mod (user_id, created_at desc);
create index if not exists chat_mod_status_idx on public.chat_mod (status, created_at desc);
create table if not exists public.chat_limits (user_id uuid primary key references public.profiles(id) on delete cascade, until timestamptz not null, closed boolean not null default false, reason text, vid bigint, by_id uuid, created_at timestamptz not null default now());
create table if not exists public.chat_usage (id bigint generated always as identity primary key, user_id uuid not null references public.profiles(id) on delete cascade, grp uuid, words int not null, h text not null, len int not null, at timestamptz not null default clock_timestamp());
create index if not exists chat_usage_idx on public.chat_usage (user_id, at desc);
create table if not exists public.chat_mute (grp uuid not null, user_id uuid not null references public.profiles(id) on delete cascade, until timestamptz not null, primary key (grp, user_id));
create table if not exists public.chat_pushed (mid bigint primary key, at timestamptz not null default now());
create table if not exists public.chat_pass (user_id uuid not null, h text not null, at timestamptz not null default now(), primary key (user_id, h));
create table if not exists public.ea_flags (k text primary key, at timestamptz not null default now());
alter table public.chat_mod enable row level security;
alter table public.chat_limits enable row level security;
alter table public.chat_usage enable row level security;
alter table public.chat_mute enable row level security;
alter table public.chat_pushed enable row level security;
alter table public.chat_pass enable row level security;
alter table public.ea_flags enable row level security;
revoke all on public.chat_mod, public.chat_limits, public.chat_usage, public.chat_mute, public.chat_pushed, public.chat_pass, public.ea_flags from anon, authenticated;
create or replace function public.ea_words(t text) returns int
language sql immutable set search_path = public as $$
select coalesce(array_length(regexp_split_to_array(nullif(trim(coalesce(t, '')), ''), '\s+'), 1), 0);
$$;
create or replace function public.ea_push_call(b jsonb) returns void
language plpgsql security definer set search_path = public as $$
begin
perform net.http_post(url := 'https://obmaexhbhkcvcndxbmzt.supabase.co/functions/v1/push', headers := '{"Content-Type":"application/json","apikey":"sb_publishable_hJRczPfIonEXKeQbwNHj2w_4VdJmE4N"}'::jsonb, body := b);
exception when others then null;
end $$;
create or replace function public.ea_mod_notify(uid uuid, k text, x text) returns void
language plpgsql security definer set search_path = public as $$
begin
insert into public.notifs (to_id, from_id, kind, extra) values (uid, null, k, left(coalesce(x, ''), 200));
perform public.ea_push_call('{"action":"sys"}'::jsonb);
end $$;
create or replace function public.ea_mod_hit(uid uuid, g uuid, k text, s int, b text, sr text, pen boolean) returns json
language plpgsql security definer set search_path = public as $$
declare v public.chat_mod; n int; m int := 0; u timestamptz; st text := 'kayit'; adm boolean := public.ea_any_admin_id(uid); a record;
begin
if s >= 3 or not pen then st := 'inceleme'; end if;
if pen and not adm then
select count(*) + 1 into n from public.chat_mod where user_id = uid and penal and status <> 'iptal' and created_at > now() - interval '30 days';
m := case when s >= 3 or n >= 8 and n < 10 then 1440 when n >= 10 then 10080 when n >= 6 then 240 when n >= 5 then 60 when n >= 3 then 10 else 0 end;
if s >= 3 and n >= 10 then m := 10080; end if;
end if;
insert into public.chat_mod (user_id, grp, kind, sev, src, penal, body, mins, status) values (uid, g, k, s, sr, pen, left(coalesce(b, ''), 500), m, st) returning * into v;
if m > 0 then
insert into public.chat_limits (user_id, until, reason, vid) values (uid, now() + make_interval(mins => m), k, v.id) on conflict (user_id) do update set until = greatest(public.chat_limits.until, excluded.until), reason = excluded.reason, vid = excluded.vid, by_id = null where not public.chat_limits.closed;
end if;
select l.until into u from public.chat_limits l where l.user_id = uid and l.until > now();
if st = 'inceleme' then
for a in select p.id from public.profiles p where public.ea_any_admin_id(p.id) and p.id <> uid limit 20 loop
insert into public.notifs (to_id, from_id, kind, extra) values (a.id, null, 'mod_review', k);
end loop;
perform public.ea_push_call('{"action":"sys"}'::jsonb);
end if;
update public.chat_mod set body = '' where body <> '' and created_at < now() - interval '30 days';
delete from public.chat_usage where at < now() - interval '1 day';
delete from public.chat_pass where at < now() - interval '10 minutes';
delete from public.chat_pushed where at < now() - interval '2 days';
return json_build_object('ok', false, 'kind', k, 'sev', s, 'vid', v.id, 'review', st = 'inceleme', 'penal', pen, 'until', u);
end $$;
create or replace function public.ea_chat_gate(uid uuid, msg text) returns json
language plpgsql stable security definer set search_path = public as $$
declare l public.chat_limits; w int := public.ea_words(msg); used int; n1 int; t0 timestamptz; dup int; hh text := md5(public.ea_mod_norm(msg)); c int;
begin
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
drop trigger if exists ea_chat_guard on public.class_messages;
create trigger ea_chat_guard before insert or update of body on public.class_messages for each row execute function public.ea_chat_guard();
create or replace function public.ea_chat_guard2() returns trigger
language plpgsql security definer set search_path = public as $$
declare t text; s record;
begin
t := case tg_table_name when 'class_polls' then to_jsonb(new)->>'question' || ' ' || (to_jsonb(new)->>'options') when 'class_settings' then coalesce(to_jsonb(new)->>'gname', '') || ' ' || coalesce(to_jsonb(new)->>'gdesc', '') else to_jsonb(new)->>'name' end;
select * into s from public.ea_mod_scan(t, true);
if s.kind is not null then raise exception 'EA_MOD:%', s.kind; end if;
return new;
end $$;
drop trigger if exists ea_chat_guard2 on public.class_polls;
create trigger ea_chat_guard2 before insert or update on public.class_polls for each row execute function public.ea_chat_guard2();
drop trigger if exists ea_chat_guard2 on public.class_settings;
create trigger ea_chat_guard2 before insert or update of gname, gdesc on public.class_settings for each row execute function public.ea_chat_guard2();
drop trigger if exists ea_chat_guard2 on public.chat_groups;
create trigger ea_chat_guard2 before insert or update of name on public.chat_groups for each row execute function public.ea_chat_guard2();
create or replace function public.ea_chat_after() returns trigger
language plpgsql security definer set search_path = public as $$
begin
perform public.ea_push_call(json_build_object('action', 'chat', 'mid', new.id)::jsonb);
return new;
end $$;
drop trigger if exists ea_chat_after on public.class_messages;
create trigger ea_chat_after after insert on public.class_messages for each row execute function public.ea_chat_after();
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
if length(msg) > 500 then raise exception 'EA_TOO_LONG'; end if;
d0 := (date_trunc('day', now() at time zone 'Europe/Istanbul')) at time zone 'Europe/Istanbul';
if not pro then
select count(*) into cm from public.class_messages where sender_id = me.id and sender_role <> 'bilge' and created_at >= d0;
if cm >= 50 then raise exception 'EA_DAY_LIMIT'; end if;
end if;
if att is not null then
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
if length(t) > greatest(500, length(coalesce(m.body, ''))) then raise exception 'EA_TOO_LONG'; end if;
if t = coalesce(m.body, '') then return; end if;
update public.class_messages set body = t, edited_at = now(), edited_by = me where id = mid;
if m.sender_id <> me then perform public.ea_log('msg_edit', m.sender_id, left(coalesce(m.body, ''), 140) || ' -> ' || left(t, 140)); end if;
end $$;
revoke all on function public.ea_words(text) from public, anon, authenticated;
revoke all on function public.ea_push_call(jsonb) from public, anon, authenticated;
revoke all on function public.ea_mod_notify(uuid, text, text) from public, anon, authenticated;
revoke all on function public.ea_mod_hit(uuid, uuid, text, int, text, text, boolean) from public, anon, authenticated;
revoke all on function public.ea_chat_gate(uuid, text) from public, anon, authenticated;
revoke all on function public.ea_chat_guard() from public, anon, authenticated;
revoke all on function public.ea_chat_guard2() from public, anon, authenticated;
revoke all on function public.ea_chat_after() from public, anon, authenticated;
revoke all on function public.chat_check(uuid, text, text) from public, anon;
grant execute on function public.chat_check(uuid, text, text) to authenticated;
select true as v42b_kurulum_tamam;
