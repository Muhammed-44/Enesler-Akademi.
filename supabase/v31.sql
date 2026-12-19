alter table public.chat_groups add column if not exists code text;
create unique index if not exists chat_groups_code_idx on public.chat_groups (code);
create or replace function public.ea_new_code() returns text
language plpgsql volatile security definer set search_path = public as $$
declare c text;
begin
loop
c := upper(substr(translate(encode(extensions.gen_random_bytes(9), 'base64'), '+/=0O1IL', ''), 1, 6));
exit when length(c) = 6 and not exists (select 1 from public.profiles where class_code = c) and not exists (select 1 from public.chat_groups where code = c);
end loop;
return c;
end $$;
do $$
declare r record;
begin
for r in select id from public.chat_groups where code is null loop
update public.chat_groups set code = public.ea_new_code() where id = r.id;
end loop;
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
if (select count(*) from public.chat_groups where owner_id = me.id) >= 30 then raise exception 'EA_LIMIT'; end if;
if exists (select 1 from public.chat_groups where owner_id = me.id and created_at > now() - interval '5 seconds') then raise exception 'EA_TOO_FAST'; end if;
insert into public.chat_groups (owner_id, name, code) values (me.id, gname, public.ea_new_code()) returning id into gid;
insert into public.class_settings (teacher_id, gname, updated_at) values (gid, gname, now()) on conflict (teacher_id) do update set gname = excluded.gname;
return gid;
end $$;
create or replace function public.my_chat_groups() returns json
language sql stable security definer set search_path = public as $$
select json_build_object('groups', coalesce((select json_agg(json_build_object('id', g.id, 'name', g.name, 'owner_id', g.owner_id, 'owner', p.name, 'mine', g.owner_id = auth.uid(), 'code', case when public.ea_can_mod(g.id) then g.code end, 'members', (select count(*) from public.chat_group_members m where m.group_id = g.id) + 1) order by g.created_at) from public.chat_groups g join public.profiles p on p.id = g.owner_id where public.ea_in_class(g.id)), '[]'::json), 'closed', coalesce((select json_agg(c.cls) from public.chat_closed c), '[]'::json), 'can_create', exists (select 1 from public.profiles where id = auth.uid() and role = 'teacher') or public.ea_is_admin(), 'super', public.ea_is_super(), 'class_code', (select class_code from public.profiles where id = auth.uid() and role = 'teacher'));
$$;
create or replace function public.class_code_valid(c text) returns boolean
language sql stable security definer set search_path = public as $$
select exists (select 1 from public.profiles where role = 'teacher' and class_code = upper(regexp_replace(coalesce(c, ''), '\s', '', 'g'))) or exists (select 1 from public.chat_groups where code = upper(regexp_replace(coalesce(c, ''), '\s', '', 'g')));
$$;
create or replace function public.join_class(code text) returns text
language plpgsql security definer set search_path = public as $$
declare t public.profiles; g public.chat_groups; k text;
begin
if auth.uid() is null then raise exception 'EA_AUTH'; end if;
k := upper(regexp_replace(coalesce(code, ''), '\s', '', 'g'));
select * into t from public.profiles where role = 'teacher' and class_code = k;
if t.id is not null then
update public.profiles set teacher_id = t.id where id = auth.uid() and role = 'student';
return t.name;
end if;
select * into g from public.chat_groups where chat_groups.code = k;
if g.id is null then
raise exception 'invalid code';
end if;
if g.owner_id <> auth.uid() then
insert into public.chat_group_members (group_id, user_id, added_by) values (g.id, auth.uid(), g.owner_id) on conflict do nothing;
end if;
return 'G|' || g.name;
end $$;
create or replace function public.ea_join_group_on_signup() returns trigger
language plpgsql security definer set search_path = public as $$
declare k text; g public.chat_groups;
begin
select upper(regexp_replace(coalesce(raw_user_meta_data->>'class_code', ''), '\s', '', 'g')) into k from auth.users where id = new.id;
if k is not null and k <> '' then
select * into g from public.chat_groups where code = k;
if g.id is not null and g.owner_id <> new.id then
insert into public.chat_group_members (group_id, user_id, added_by) values (g.id, new.id, g.owner_id) on conflict do nothing;
end if;
end if;
return new;
exception when others then return new;
end $$;
drop trigger if exists ea_join_group_on_signup on public.profiles;
create trigger ea_join_group_on_signup after insert on public.profiles for each row execute function public.ea_join_group_on_signup();
revoke all on function public.ea_new_code() from public, anon, authenticated;
revoke all on function public.ea_join_group_on_signup() from public, anon, authenticated;
revoke all on function public.create_chat_group(text) from public, anon;
revoke all on function public.my_chat_groups() from public, anon;
revoke all on function public.join_class(text) from public, anon;
grant execute on function public.create_chat_group(text) to authenticated;
grant execute on function public.my_chat_groups() to authenticated;
grant execute on function public.join_class(text) to authenticated;
grant execute on function public.class_code_valid(text) to anon, authenticated;
select count(*) as v31_kurulum_tamam from public.chat_groups where code is null;
