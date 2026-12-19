alter table public.profiles add column if not exists code_at timestamptz not null default now();
alter table public.chat_groups add column if not exists code_at timestamptz not null default now();
create table if not exists public.class_join_fail (id bigserial primary key, user_id uuid, at timestamptz not null default now());
create index if not exists class_join_fail_idx on public.class_join_fail (user_id, at);
alter table public.class_join_fail enable row level security;
create or replace function public.ea_norm(x text) returns text
language sql immutable set search_path = public as $$
select regexp_replace(lower(translate(coalesce(x, ''), U&'\0130I\0131\00C7\00E7\011E\011F\00D6\00F6\015E\015F\00DC\00FC', 'iiiccggoossuu')), '[^a-z0-9]', '', 'g');
$$;
create or replace function public.ea_code_fresh(t timestamptz) returns boolean
language sql stable set search_path = public as $$
select coalesce(t, now() - interval '2 days') > now() - interval '24 hours';
$$;
create or replace function public.ea_refresh_codes() returns json
language plpgsql security definer set search_path = public as $$
declare me public.profiles; r record;
begin
select * into me from public.profiles where id = auth.uid();
if me.id is null then raise exception 'EA_AUTH'; end if;
if me.role = 'teacher' and not public.ea_code_fresh(me.code_at) then
update public.profiles set class_code = public.ea_new_code(), code_at = now() where id = me.id;
end if;
for r in select id from public.chat_groups where owner_id = me.id and not public.ea_code_fresh(code_at) loop
update public.chat_groups set code = public.ea_new_code(), code_at = now() where id = r.id;
end loop;
return (select json_build_object('code', p.class_code, 'expires', p.code_at + interval '24 hours', 'name', (select gname from public.class_settings where teacher_id = p.id)) from public.profiles p where p.id = me.id);
end $$;
create or replace function public.rotate_class_code(gid uuid default null) returns json
language plpgsql security definer set search_path = public as $$
declare me public.profiles;
begin
select * into me from public.profiles where id = auth.uid();
if me.id is null then raise exception 'EA_AUTH'; end if;
if gid is null then
if me.role <> 'teacher' then raise exception 'EA_NOT_ALLOWED'; end if;
update public.profiles set class_code = public.ea_new_code(), code_at = now() where id = me.id;
else
if not exists (select 1 from public.chat_groups where id = gid and (owner_id = me.id or public.ea_is_admin())) then raise exception 'EA_NOT_ALLOWED'; end if;
update public.chat_groups set code = public.ea_new_code(), code_at = now() where id = gid;
return (select json_build_object('code', code, 'expires', code_at + interval '24 hours', 'name', name) from public.chat_groups where id = gid);
end if;
return public.ea_refresh_codes();
end $$;
create or replace function public.set_class_name(n text) returns text
language plpgsql security definer set search_path = public as $$
declare me public.profiles;
begin
select * into me from public.profiles where id = auth.uid();
if me.id is null or me.role <> 'teacher' then raise exception 'EA_NOT_ALLOWED'; end if;
n := left(trim(coalesce(n, '')), 40);
if public.ea_norm(n) = '' then raise exception 'EA_EMPTY'; end if;
insert into public.class_settings (teacher_id, gname, updated_at) values (me.id, n, now()) on conflict (teacher_id) do update set gname = excluded.gname, updated_at = now();
return n;
end $$;
create or replace function public.class_code_valid(c text) returns boolean
language sql stable security definer set search_path = public as $$
select exists (select 1 from public.profiles where role = 'teacher' and class_code = upper(regexp_replace(coalesce(c, ''), '\s', '', 'g')) and public.ea_code_fresh(code_at)) or exists (select 1 from public.chat_groups where code = upper(regexp_replace(coalesce(c, ''), '\s', '', 'g')) and public.ea_code_fresh(code_at));
$$;
create or replace function public.class_name_ok(c text, n text) returns boolean
language sql stable security definer set search_path = public as $$
select exists (select 1 from public.profiles p left join public.class_settings s on s.teacher_id = p.id where p.role = 'teacher' and p.class_code = upper(regexp_replace(coalesce(c, ''), '\s', '', 'g')) and public.ea_code_fresh(p.code_at) and (public.ea_norm(s.gname) = '' or public.ea_norm(s.gname) = public.ea_norm(n))) or exists (select 1 from public.chat_groups g where g.code = upper(regexp_replace(coalesce(c, ''), '\s', '', 'g')) and public.ea_code_fresh(g.code_at) and public.ea_norm(g.name) = public.ea_norm(n));
$$;
drop function if exists public.join_class(text);
create or replace function public.join_class(code text, cname text default null) returns text
language plpgsql security definer set search_path = public as $$
declare t public.profiles; g public.chat_groups; k text; want text;
begin
if auth.uid() is null then raise exception 'EA_AUTH'; end if;
if (select count(*) from public.class_join_fail where user_id = auth.uid() and at > now() - interval '10 minutes') >= 5 then return 'ERR_WAIT'; end if;
k := upper(regexp_replace(coalesce(code, ''), '\s', '', 'g'));
select * into t from public.profiles where role = 'teacher' and class_code = k and public.ea_code_fresh(code_at);
if t.id is not null then
select gname into want from public.class_settings where teacher_id = t.id;
if public.ea_norm(want) <> '' and cname is null then return 'NEED'; end if;
if public.ea_norm(want) <> '' and public.ea_norm(want) <> public.ea_norm(cname) then
insert into public.class_join_fail (user_id) values (auth.uid());
return 'ERR_NAME';
end if;
update public.profiles set teacher_id = t.id where id = auth.uid() and role = 'student';
return t.name;
end if;
select * into g from public.chat_groups where chat_groups.code = k and public.ea_code_fresh(code_at);
if g.id is null then
insert into public.class_join_fail (user_id) values (auth.uid());
return 'ERR_CODE';
end if;
if cname is null then return 'NEED'; end if;
if public.ea_norm(g.name) <> public.ea_norm(cname) then
insert into public.class_join_fail (user_id) values (auth.uid());
return 'ERR_NAME';
end if;
if g.owner_id <> auth.uid() then
insert into public.chat_group_members (group_id, user_id, added_by) values (g.id, auth.uid(), g.owner_id) on conflict do nothing;
end if;
return 'G|' || g.name;
end $$;
create or replace function public.ea_after_user() returns trigger
language plpgsql security definer set search_path = public, extensions as $$
declare m jsonb := new.raw_user_meta_data; c text; t uuid;
begin
if m->>'role' = 'teacher' then
c := public.ea_new_code();
else
select p.id into t from public.profiles p left join public.class_settings s on s.teacher_id = p.id where p.role = 'teacher' and p.class_code = upper(nullif(trim(m->>'class_code'), '')) and public.ea_code_fresh(p.code_at) and (public.ea_norm(s.gname) = '' or public.ea_norm(s.gname) = public.ea_norm(m->>'class_name'));
end if;
insert into public.profiles (id, username, name, role, cls, class_code, teacher_id) values (new.id, m->>'username', coalesce(nullif(trim(left(m->>'name', 30)), ''), m->>'username'), m->>'role', case when m->>'role' = 'teacher' then U&'\00D6\011Fretmen' else left(m->>'cls', 20) end, c, t);
insert into public.user_data (id) values (new.id) on conflict do nothing;
return new;
end $$;
create or replace function public.ea_join_group_on_signup() returns trigger
language plpgsql security definer set search_path = public as $$
declare k text; n text; g public.chat_groups;
begin
select upper(regexp_replace(coalesce(raw_user_meta_data->>'class_code', ''), '\s', '', 'g')), raw_user_meta_data->>'class_name' into k, n from auth.users where id = new.id;
if k is not null and k <> '' then
select * into g from public.chat_groups where code = k and public.ea_code_fresh(code_at);
if g.id is not null and g.owner_id <> new.id and public.ea_norm(g.name) = public.ea_norm(n) then
insert into public.chat_group_members (group_id, user_id, added_by) values (g.id, new.id, g.owner_id) on conflict do nothing;
end if;
end if;
return new;
exception when others then return new;
end $$;
revoke all on function public.ea_refresh_codes() from public, anon;
revoke all on function public.rotate_class_code(uuid) from public, anon;
revoke all on function public.set_class_name(text) from public, anon;
revoke all on function public.join_class(text, text) from public, anon;
grant execute on function public.ea_refresh_codes() to authenticated;
grant execute on function public.rotate_class_code(uuid) to authenticated;
grant execute on function public.set_class_name(text) to authenticated;
grant execute on function public.join_class(text, text) to authenticated;
grant execute on function public.class_code_valid(text) to anon, authenticated;
grant execute on function public.class_name_ok(text, text) to anon, authenticated;
select count(*) as v32_kurulum_tamam from public.profiles where code_at is not null;
