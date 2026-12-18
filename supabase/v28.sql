alter table public.class_messages add column if not exists reply_to bigint;
alter table public.class_messages add column if not exists poll boolean not null default false;
create table if not exists public.class_polls (msg_id bigint primary key references public.class_messages(id) on delete cascade, teacher_id uuid not null, question text not null, options jsonb not null, multi boolean not null default false, created_at timestamptz not null default now());
create table if not exists public.class_poll_votes (msg_id bigint not null references public.class_polls(msg_id) on delete cascade, user_id uuid not null, opt int not null, created_at timestamptz not null default now(), primary key (msg_id, user_id, opt));
alter table public.class_polls enable row level security;
alter table public.class_poll_votes enable row level security;
revoke all on public.class_polls from anon, authenticated;
revoke all on public.class_poll_votes from anon, authenticated;
create or replace function public.ea_in_class(t uuid) returns boolean
language sql stable security definer set search_path = public as $$
select auth.uid() = t or public.ea_is_admin() or exists (select 1 from public.profiles p where p.id = auth.uid() and p.teacher_id = t);
$$;
create or replace function public.send_class_message4(msg text, att text default null, att_name text default null, cls uuid default null, reply bigint default null) returns bigint
language plpgsql security definer set search_path = public as $$
declare nid bigint;
begin
nid := public.send_class_message3(msg, att, att_name, cls);
if reply is not null then
update public.class_messages m set reply_to = reply where m.id = nid and exists (select 1 from public.class_messages r where r.id = reply and r.teacher_id = m.teacher_id);
end if;
return nid;
end $$;
create or replace function public.set_class_reply(mid bigint, reply bigint) returns void
language plpgsql security definer set search_path = public as $$
begin
update public.class_messages m set reply_to = reply where m.id = mid and m.sender_id = auth.uid() and m.reply_to is null and exists (select 1 from public.class_messages r where r.id = reply and r.teacher_id = m.teacher_id);
end $$;
create or replace function public.create_class_poll(q text, opts text[], multi boolean default false, cls uuid default null) returns bigint
language plpgsql security definer set search_path = public as $$
declare nid bigint; o text[]; t uuid;
begin
q := trim(coalesce(q, ''));
if length(q) < 1 or length(q) > 300 then raise exception 'EA_POLL_BAD'; end if;
select array_agg(left(trim(x), 100)) into o from unnest(opts) as x where trim(x) <> '';
if o is null or array_length(o, 1) < 2 or array_length(o, 1) > 10 then raise exception 'EA_POLL_BAD'; end if;
nid := public.send_class_message3('Anket: ' || q, null, null, cls);
select teacher_id into t from public.class_messages where id = nid;
insert into public.class_polls (msg_id, teacher_id, question, options, multi) values (nid, t, q, to_jsonb(o), coalesce(multi, false));
update public.class_messages set poll = true where id = nid;
return nid;
end $$;
create or replace function public.class_polls_get(ids bigint[]) returns json
language sql stable security definer set search_path = public as $$
select coalesce(json_agg(json_build_object('msg_id', p.msg_id, 'question', p.question, 'options', p.options, 'multi', p.multi,
'counts', (select coalesce(json_agg(c order by i), '[]'::json) from (select i, (select count(*) from public.class_poll_votes v where v.msg_id = p.msg_id and v.opt = i) as c from generate_series(0, jsonb_array_length(p.options) - 1) as i) z),
'mine', (select coalesce(json_agg(v.opt), '[]'::json) from public.class_poll_votes v where v.msg_id = p.msg_id and v.user_id = auth.uid()),
'voters', (select count(distinct v.user_id) from public.class_poll_votes v where v.msg_id = p.msg_id))), '[]'::json)
from public.class_polls p where p.msg_id = any(ids) and public.ea_in_class(p.teacher_id);
$$;
create or replace function public.vote_class_poll(mid bigint, opts int[]) returns json
language plpgsql security definer set search_path = public as $$
declare p public.class_polls; n int;
begin
select * into p from public.class_polls where msg_id = mid;
if p.msg_id is null or not public.ea_in_class(p.teacher_id) then raise exception 'EA_NO_POLL'; end if;
if exists (select 1 from public.bans where user_id = auth.uid() and until > now()) then raise exception 'EA_BANNED'; end if;
n := jsonb_array_length(p.options);
delete from public.class_poll_votes where msg_id = mid and user_id = auth.uid();
insert into public.class_poll_votes (msg_id, user_id, opt) select mid, auth.uid(), x from (select distinct x from unnest(opts) as x where x >= 0 and x < n) z where p.multi or x = (select min(y) from unnest(opts) as y where y >= 0 and y < n);
return public.class_polls_get(array[mid]);
end $$;
revoke all on function public.ea_in_class(uuid) from public, anon;
revoke all on function public.send_class_message4(text, text, text, uuid, bigint) from public, anon;
revoke all on function public.set_class_reply(bigint, bigint) from public, anon;
revoke all on function public.create_class_poll(text, text[], boolean, uuid) from public, anon;
revoke all on function public.class_polls_get(bigint[]) from public, anon;
revoke all on function public.vote_class_poll(bigint, int[]) from public, anon;
grant execute on function public.ea_in_class(uuid) to authenticated;
grant execute on function public.send_class_message4(text, text, text, uuid, bigint) to authenticated;
grant execute on function public.set_class_reply(bigint, bigint) to authenticated;
grant execute on function public.create_class_poll(text, text[], boolean, uuid) to authenticated;
grant execute on function public.class_polls_get(bigint[]) to authenticated;
grant execute on function public.vote_class_poll(bigint, int[]) to authenticated;
select true as v28_kurulum_tamam;
