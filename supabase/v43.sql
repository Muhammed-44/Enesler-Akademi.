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
select true as v43_kurulum_tamam;
