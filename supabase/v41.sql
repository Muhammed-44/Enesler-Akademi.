create table if not exists public.chat_reads (grp uuid not null, user_id uuid not null references public.profiles(id) on delete cascade, kind smallint not null check (kind in (1, 2)), upto bigint not null, at timestamptz not null default now(), primary key (grp, user_id, kind, upto));
alter table public.chat_reads enable row level security;
revoke all on public.chat_reads from anon, authenticated;
create or replace function public.ea_chat_people(g uuid) returns setof uuid
language sql stable security definer set search_path = public as $$
select p.id from public.profiles p where p.id = g or p.teacher_id = g
union select cg.owner_id from public.chat_groups cg where cg.id = g
union select gm.user_id from public.chat_group_members gm where gm.group_id = g;
$$;
create or replace function public.chat_got() returns void
language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid();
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
create or replace function public.chat_seen(g uuid, last_id bigint) returns void
language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); m bigint;
begin
if me is null or not public.ea_in_class(g) then return; end if;
if not exists (select 1 from public.ea_chat_people(g) x where x = me) then return; end if;
select max(c.id) into m from public.class_messages c where c.teacher_id = g and c.id <= last_id;
if m is null or m <= coalesce((select max(r.upto) from public.chat_reads r where r.grp = g and r.user_id = me and r.kind = 2), 0) then return; end if;
insert into public.chat_reads (grp, user_id, kind, upto) values (g, me, 2, m) on conflict do nothing;
end $$;
create or replace function public.chat_ticks(g uuid) returns json
language plpgsql stable security definer set search_path = public as $$
declare r json;
begin
if not public.ea_in_class(g) then raise exception 'EA_NOT_ALLOWED'; end if;
select json_build_object('n', count(*), 'got', coalesce(min(t.got), 0), 'seen', coalesce(min(t.seen), 0)) into r from (
select coalesce((select max(c.upto) from public.chat_reads c where c.grp = g and c.user_id = x), 0) as got, coalesce((select max(c.upto) from public.chat_reads c where c.grp = g and c.user_id = x and c.kind = 2), 0) as seen from public.ea_chat_people(g) x where x <> auth.uid()) t;
return r;
end $$;
create or replace function public.chat_msg_info(mid bigint) returns json
language plpgsql stable security definer set search_path = public as $$
declare m public.class_messages; r json;
begin
select * into m from public.class_messages where id = mid;
if m.id is null then raise exception 'EA_NOT_FOUND'; end if;
if m.sender_id <> auth.uid() or not public.ea_in_class(m.teacher_id) then raise exception 'EA_NOT_ALLOWED'; end if;
select coalesce(json_agg(json_build_object('id', p.id, 'name', p.name, 'username', p.username, 'got', (select min(c.at) from public.chat_reads c where c.grp = m.teacher_id and c.user_id = p.id and c.upto >= mid), 'seen', (select min(c.at) from public.chat_reads c where c.grp = m.teacher_id and c.user_id = p.id and c.kind = 2 and c.upto >= mid)) order by p.name), '[]'::json) into r from public.profiles p where p.id <> m.sender_id and p.id in (select public.ea_chat_people(m.teacher_id));
return r;
end $$;
alter table public.class_messages add column if not exists edited_at timestamptz;
alter table public.class_messages add column if not exists edited_by uuid;
create or replace function public.edit_class_message(mid bigint, msg text) returns void
language plpgsql security definer set search_path = public as $$
declare m public.class_messages; me uuid := auth.uid(); t text := trim(coalesce(msg, ''));
begin
select * into m from public.class_messages where id = mid;
if me is null or m.id is null then raise exception 'EA_NOT_FOUND'; end if;
if m.poll then raise exception 'EA_NOT_ALLOWED'; end if;
if not public.ea_is_admin() then
if m.sender_id <> me or not public.ea_in_class(m.teacher_id) then raise exception 'EA_NOT_ALLOWED'; end if;
if exists (select 1 from public.bans b where b.user_id = me and b.until > now()) then raise exception 'EA_BANNED'; end if;
if not public.ea_can_mod(m.teacher_id) then
if exists (select 1 from public.class_settings c where c.teacher_id = m.teacher_id and c.admins_only) then raise exception 'EA_ADMINS_ONLY'; end if;
if exists (select 1 from public.class_mutes c where c.teacher_id = m.teacher_id and c.user_id = me and c.until > now()) then raise exception 'EA_MUTED'; end if;
end if;
end if;
if t = '' and not m.has_img and m.file_name is null then raise exception 'EA_EMPTY'; end if;
if length(t) > (case when public.ea_is_pro_id(me) then 50000 else 10000 end) then raise exception 'EA_TOO_LONG'; end if;
if t = coalesce(m.body, '') then return; end if;
update public.class_messages set body = t, edited_at = now(), edited_by = me where id = mid;
if m.sender_id <> me then perform public.ea_log('msg_edit', m.sender_id, left(coalesce(m.body, ''), 140) || ' -> ' || left(t, 140)); end if;
end $$;
revoke all on function public.ea_chat_people(uuid) from public, anon, authenticated;
revoke all on function public.chat_got() from public, anon;
revoke all on function public.chat_seen(uuid, bigint) from public, anon;
revoke all on function public.chat_ticks(uuid) from public, anon;
revoke all on function public.chat_msg_info(bigint) from public, anon;
grant execute on function public.chat_got() to authenticated;
grant execute on function public.chat_seen(uuid, bigint) to authenticated;
grant execute on function public.chat_ticks(uuid) to authenticated;
grant execute on function public.chat_msg_info(bigint) to authenticated;
revoke all on function public.edit_class_message(bigint, text) from public, anon;
grant execute on function public.edit_class_message(bigint, text) to authenticated;
select true as v41_kurulum_tamam;
