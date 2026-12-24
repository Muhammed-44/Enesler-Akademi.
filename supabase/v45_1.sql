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
select true as v45_parca_1_tamam;
