create index if not exists class_messages_grp_sender_idx on public.class_messages (teacher_id, sender_id, id desc);
create or replace function public.ea_chat_ev(g uuid, u uuid) returns bigint
language sql stable security definer set search_path = public as $$
select greatest(coalesce((select max(m.id) from public.class_messages m where m.teacher_id = g and m.sender_id = u and m.sender_role <> 'bilge'), 0), coalesce((select max(v.msg_id) from public.class_poll_votes v join public.class_polls p on p.msg_id = v.msg_id where p.teacher_id = g and v.user_id = u), 0));
$$;
create or replace function public.chat_ticks(g uuid) returns json
language plpgsql stable security definer set search_path = public as $$
declare r json;
begin
if not public.ea_in_class(g) then raise exception 'EA_NOT_ALLOWED'; end if;
select json_build_object('n', count(*), 'got', coalesce(min(greatest(t.got, t.ev)), 0), 'seen', coalesce(min(greatest(t.seen, t.ev)), 0)) into r from (
select coalesce((select max(c.upto) from public.chat_reads c where c.grp = g and c.user_id = x), 0) as got, coalesce((select max(c.upto) from public.chat_reads c where c.grp = g and c.user_id = x and c.kind = 2), 0) as seen, public.ea_chat_ev(g, x) as ev from public.ea_chat_people(g) x where x <> auth.uid()) t;
return r;
end $$;
create or replace function public.chat_msg_info(mid bigint) returns json
language plpgsql stable security definer set search_path = public as $$
declare m public.class_messages; r json;
begin
select * into m from public.class_messages where id = mid;
if m.id is null then raise exception 'EA_NOT_FOUND'; end if;
if m.sender_id <> auth.uid() or not public.ea_in_class(m.teacher_id) then raise exception 'EA_NOT_ALLOWED'; end if;
select coalesce(json_agg(json_build_object('id', q.id, 'name', q.name, 'username', q.username, 'got', least(q.got, q.ev), 'seen', least(q.seen, q.ev)) order by q.name), '[]'::json) into r from (
select p.id, p.name, p.username,
(select min(c.at) from public.chat_reads c where c.grp = m.teacher_id and c.user_id = p.id and c.upto >= mid) as got,
(select min(c.at) from public.chat_reads c where c.grp = m.teacher_id and c.user_id = p.id and c.kind = 2 and c.upto >= mid) as seen,
least((select min(x.created_at) from public.class_messages x where x.teacher_id = m.teacher_id and x.sender_id = p.id and x.sender_role <> 'bilge' and x.id > mid), (select min(v.created_at) from public.class_poll_votes v join public.class_polls k on k.msg_id = v.msg_id where k.teacher_id = m.teacher_id and v.user_id = p.id and v.msg_id >= mid)) as ev
from public.profiles p where p.id <> m.sender_id and p.id in (select public.ea_chat_people(m.teacher_id))) q;
return r;
end $$;
revoke all on function public.ea_chat_ev(uuid, uuid) from public, anon, authenticated;
revoke all on function public.chat_ticks(uuid) from public, anon;
revoke all on function public.chat_msg_info(bigint) from public, anon;
grant execute on function public.chat_ticks(uuid) to authenticated;
grant execute on function public.chat_msg_info(bigint) to authenticated;
delete from public.ea_mod_words where kind = 'argo' or pat like '(?:)%';
insert into public.ea_mod_words (kind, sev, mode, pat) values
('hakaret', 1, 0, '(?:)\m(salak|aptal|gerzek|embesil|dangalak|andaval|ahmak|beyinsiz|manyak|geri ?zekal[i1]|mankafa) ((ve|bir|tam|cok) )?(salak|aptal|gerzek|embesil|dangalak|andaval|ahmak|beyinsiz|manyak|geri ?zekal[i1]|mankafa|mal|deli|esek|okuz|kopek|hayvan|it|ezik|domuz|maymun|h[i1]yar)\M(?!.*\m(ne demek|anlam|kelime))'),
('hakaret', 1, 0, '(?:)\m(salak|aptal|gerzek|embesil|dangalak|andaval|ahmak|beyinsiz|manyak|geri ?zekal[i1]|mankafa|mal|deli|esek|okuz|kopek|hayvan|it|ezik|domuz|maymun|h[i1]yar) ((ve|bir|tam|cok) )?(salak|aptal|gerzek|embesil|dangalak|andaval|ahmak|beyinsiz|manyak|geri ?zekal[i1]|mankafa)\M(?!.*\m(ne demek|anlam|kelime))'),
('argo', 0, 0, '\m(salak|aptal|ahmak|beyinsiz|manyak|mankafa|avanak|hoduk|zibidi|dalama|h[i1]yar|k[i1]ro|keko)(s[i1]n|s[i1]n[i1]z|lar|lara|lar[i1]|[i1]m|a|[i1])?\M'),
('argo', 0, 0, '\m(u?lan)\M'),
('argo', 0, 0, '^(cok |tam |ne )?mal( (mal|gibi|ya|herif|cocuk))*$'),
('argo', 0, 0, '\m(mal|esek|okuz) (gibi|herif|kafal[i1])'),
('argo', 0, 0, '\mbok(tan|lu|um|unu)?\M');
create or replace function public.ea_mod_scan(t text, trusted boolean default false) returns table (kind text, sev smallint)
language plpgsql stable security definer set search_path = public as $$
declare n text := public.ea_mod_norm(t); f text := replace(public.ea_mod_norm(t), '1', 'i'); r text := lower(coalesce(t, '')); skip boolean;
begin
skip := public.ea_mod_report(t) or n ~ '\m(ne demek|demektir|denir|anlam\w*|kelime\w*|arapca\w*|ingilizce\w*)\M';
return query select w.kind, w.sev from public.ea_mod_words w where (case w.mode when 0 then n when 1 then f else r end) ~ (case when w.mode = 2 then '(?i)' || w.pat else w.pat end) and not (trusted and w.kind in ('kisisel', 'dolandiricilik')) and not (skip and w.kind = 'argo') order by w.sev desc, w.id limit 1;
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
if s.kind = 'argo' then return json_build_object('ok', false, 'kind', 'argo'); end if;
if s.kind is not null then return public.ea_mod_hit(me, g, s.kind, s.sev, full_t, 'kural', not public.ea_mod_report(full_t)); end if;
return r;
end $$;
create or replace function public.class_poll_voters(mid bigint) returns json
language plpgsql stable security definer set search_path = public as $$
declare k public.class_polls;
begin
select * into k from public.class_polls where msg_id = mid;
if k.msg_id is null or not public.ea_in_class(k.teacher_id) then raise exception 'EA_NOT_ALLOWED'; end if;
return coalesce((select json_agg(json_build_object('id', p.id, 'name', p.name, 'username', p.username, 'opt', v.opt, 'at', v.created_at) order by v.created_at) from public.class_poll_votes v join public.profiles p on p.id = v.user_id where v.msg_id = mid), '[]'::json);
end $$;
create table if not exists public.class_reacts (msg_id bigint not null references public.class_messages(id) on delete cascade, user_id uuid not null references public.profiles(id) on delete cascade, emo smallint not null check (emo between 0 and 5), at timestamptz not null default now(), primary key (msg_id, user_id));
alter table public.class_reacts enable row level security;
revoke all on public.class_reacts from anon, authenticated;
create or replace function public.class_reacts_get(ids bigint[]) returns json
language sql stable security definer set search_path = public as $$
select coalesce(json_agg(json_build_object('m', x.msg_id, 'u', x.user_id, 'n', p.name, 'un', p.username, 'e', x.emo) order by x.at), '[]'::json) from public.class_reacts x join public.class_messages m on m.id = x.msg_id join public.profiles p on p.id = x.user_id where x.msg_id = any(ids[1:300]) and public.ea_in_class(m.teacher_id);
$$;
create or replace function public.class_react(mid bigint, e int) returns void
language plpgsql security definer set search_path = public as $$
declare g uuid; me uuid := auth.uid();
begin
select teacher_id into g from public.class_messages where id = mid;
if me is null or g is null or not public.ea_in_class(g) then raise exception 'EA_NOT_ALLOWED'; end if;
if exists (select 1 from public.bans b where b.user_id = me and b.until > now()) or exists (select 1 from public.chat_limits l where l.user_id = me and l.until > now()) then raise exception 'EA_BANNED'; end if;
if e < 0 then delete from public.class_reacts where msg_id = mid and user_id = me; return; end if;
insert into public.class_reacts (msg_id, user_id, emo) values (mid, me, e) on conflict (msg_id, user_id) do update set emo = excluded.emo, at = now();
end $$;
revoke all on function public.class_poll_voters(bigint) from public, anon;
revoke all on function public.class_reacts_get(bigint[]) from public, anon;
revoke all on function public.class_react(bigint, int) from public, anon;
grant execute on function public.class_poll_voters(bigint) to authenticated;
grant execute on function public.class_reacts_get(bigint[]) to authenticated;
grant execute on function public.class_react(bigint, int) to authenticated;
create or replace function public.ea_my_student(uid uuid) returns boolean
language sql stable security definer set search_path = public as $$
select exists (select 1 from public.profiles p where p.id = uid and p.role = 'student' and (p.teacher_id = auth.uid() or exists (select 1 from public.chat_groups g join public.chat_group_members m on m.group_id = g.id where g.owner_id = auth.uid() and m.user_id = uid)));
$$;
create or replace function public.teacher_classes() returns json
language plpgsql security definer set search_path = public as $$
begin
if not exists (select 1 from public.profiles where id = auth.uid() and role = 'teacher') then raise exception 'EA_NOT_ALLOWED'; end if;
perform public.ea_refresh_codes();
return json_build_object(
'classes', coalesce((select json_agg(json_build_object('id', g.id, 'name', g.name, 'code', g.code, 'expires', g.code_at + interval '24 hours', 'members', coalesce((select json_agg(m.user_id) from public.chat_group_members m join public.profiles p on p.id = m.user_id where m.group_id = g.id and p.role = 'student'), '[]'::json)) order by g.created_at, g.name) from public.chat_groups g where g.owner_id = auth.uid()), '[]'::json),
'students', coalesce((select json_agg(json_build_object('id', p.id, 'username', p.username, 'name', p.name, 'cls', p.cls, 'main', p.teacher_id is not distinct from auth.uid()) order by p.name) from public.profiles p where public.ea_my_student(p.id)), '[]'::json));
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
if c + n >= 30 and not public.ea_any_admin_id(auth.uid()) then raise exception 'EA_LIMIT'; end if;
insert into public.chat_groups (owner_id, name, code, created_at) values (auth.uid(), x, public.ea_new_code(), clock_timestamp()) returning id into gid;
insert into public.class_settings (teacher_id, gname, updated_at) values (gid, x, now()) on conflict (teacher_id) do update set gname = excluded.gname;
n := n + 1;
end loop;
return n;
end $$;
create or replace function public.rename_class(gid uuid, n text) returns text
language plpgsql security definer set search_path = public as $$
begin
if not exists (select 1 from public.chat_groups where id = gid and owner_id = auth.uid()) then raise exception 'EA_NOT_ALLOWED'; end if;
n := left(trim(coalesce(n, '')), 40);
if public.ea_norm(n) = '' then raise exception 'EA_EMPTY'; end if;
if exists (select 1 from public.chat_groups where owner_id = auth.uid() and id <> gid and public.ea_norm(name) = public.ea_norm(n)) then raise exception 'EA_DUP'; end if;
insert into public.class_settings (teacher_id, gname, updated_at) values (gid, n, now()) on conflict (teacher_id) do update set gname = excluded.gname, updated_at = now();
update public.chat_groups set name = n where id = gid;
return n;
end $$;
create or replace function public.delete_class(gid uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
if not exists (select 1 from public.chat_groups where id = gid and owner_id = auth.uid()) then raise exception 'EA_NOT_ALLOWED'; end if;
if exists (select 1 from public.chat_group_members where group_id = gid) or exists (select 1 from public.class_messages where teacher_id = gid) then raise exception 'EA_NOT_EMPTY'; end if;
delete from public.class_settings where teacher_id = gid;
delete from public.chat_groups where id = gid;
end $$;
create or replace function public.ea_sync_gname() returns trigger
language plpgsql security definer set search_path = public as $$
begin
if public.ea_norm(new.gname) <> '' then update public.chat_groups set name = left(trim(new.gname), 40) where id = new.teacher_id and name is distinct from left(trim(new.gname), 40); end if;
return null;
end $$;
drop trigger if exists ea_sync_gname on public.class_settings;
create trigger ea_sync_gname after insert or update of gname on public.class_settings for each row execute function public.ea_sync_gname();
update public.chat_groups g set name = left(trim(s.gname), 40) from public.class_settings s where s.teacher_id = g.id and public.ea_norm(s.gname) <> '' and g.name is distinct from left(trim(s.gname), 40);
create or replace function public.assign_homework(student_ids uuid[], p_title text, p_body text, p_kind text, p_ref text, p_due date) returns integer
language plpgsql security definer set search_path = public as $$
declare n integer;
begin
if not exists (select 1 from public.profiles where id = auth.uid() and role = 'teacher') then raise exception 'only teachers'; end if;
if coalesce(trim(p_title), '') = '' then raise exception 'title required'; end if;
insert into public.homework (teacher_id, student_id, title, body, kind, ref, due)
select auth.uid(), p.id, left(trim(p_title), 120), left(coalesce(p_body, ''), 2000), coalesce(nullif(p_kind, ''), 'serbest'), nullif(p_ref, ''), p_due from public.profiles p where p.id = any(student_ids) and public.ea_my_student(p.id);
get diagnostics n = row_count;
return n;
end $$;
create or replace function public.teacher_student_data(sid uuid) returns jsonb
language sql stable security definer set search_path = public as $$
select d.data from public.user_data d where d.id = sid and public.ea_my_student(sid);
$$;
revoke all on function public.ea_my_student(uuid) from public, anon, authenticated;
revoke all on function public.teacher_classes() from public, anon;
revoke all on function public.create_classes(text[]) from public, anon;
revoke all on function public.rename_class(uuid, text) from public, anon;
revoke all on function public.delete_class(uuid) from public, anon;
revoke all on function public.ea_sync_gname() from public, anon, authenticated;
grant execute on function public.teacher_classes() to authenticated;
grant execute on function public.create_classes(text[]) to authenticated;
grant execute on function public.rename_class(uuid, text) to authenticated;
grant execute on function public.delete_class(uuid) to authenticated;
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
select true as v43_44_45_kurulum_tamam;
