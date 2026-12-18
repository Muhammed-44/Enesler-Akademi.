create table if not exists public.chat_groups (id uuid primary key default gen_random_uuid(), owner_id uuid not null references public.profiles(id) on delete cascade, name text not null check (length(name) between 1 and 40), created_at timestamptz not null default now());
create table if not exists public.chat_group_members (group_id uuid not null references public.chat_groups(id) on delete cascade, user_id uuid not null references public.profiles(id) on delete cascade, added_by uuid, created_at timestamptz not null default now(), primary key (group_id, user_id));
create index if not exists chat_group_members_user_idx on public.chat_group_members (user_id);
create index if not exists chat_groups_owner_idx on public.chat_groups (owner_id);
create table if not exists public.chat_closed (cls uuid primary key, by_id uuid, created_at timestamptz not null default now());
alter table public.chat_groups enable row level security;
alter table public.chat_group_members enable row level security;
alter table public.chat_closed enable row level security;
revoke all on public.chat_groups from anon, authenticated;
revoke all on public.chat_group_members from anon, authenticated;
revoke all on public.chat_closed from anon, authenticated;
alter table public.class_messages drop constraint if exists class_messages_teacher_id_fkey;
alter table public.class_settings drop constraint if exists class_settings_teacher_id_fkey;
alter table public.class_mutes drop constraint if exists class_mutes_teacher_id_fkey;
create or replace function public.ea_in_class(t uuid) returns boolean
language sql stable security definer set search_path = public as $$
select t is not null and auth.uid() is not null and (public.ea_is_super() or not exists (select 1 from public.chat_closed c where c.cls = t)) and (auth.uid() = t or public.ea_is_admin() or exists (select 1 from public.profiles p where p.id = auth.uid() and p.teacher_id = t) or exists (select 1 from public.chat_groups g where g.id = t and g.owner_id = auth.uid()) or exists (select 1 from public.chat_group_members m where m.group_id = t and m.user_id = auth.uid()));
$$;
create or replace function public.ea_can_mod(cls uuid) returns boolean
language sql stable security definer set search_path = public as $$
select cls is not null and (cls = auth.uid() or public.ea_is_admin() or exists (select 1 from public.chat_groups g where g.id = cls and g.owner_id = auth.uid()));
$$;
drop policy if exists "class messages read" on public.class_messages;
create policy "class messages read" on public.class_messages for select to authenticated using (public.ea_in_class(teacher_id));
drop policy if exists "class images read" on public.class_images;
create policy "class images read" on public.class_images for select to authenticated using (public.ea_in_class(teacher_id));
drop policy if exists "class settings read" on public.class_settings;
create policy "class settings read" on public.class_settings for select to authenticated using (public.ea_in_class(teacher_id));
drop policy if exists "class mutes read" on public.class_mutes;
create policy "class mutes read" on public.class_mutes for select to authenticated using (user_id = auth.uid() or public.ea_in_class(teacher_id));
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
insert into public.chat_groups (owner_id, name) values (me.id, gname) returning id into gid;
insert into public.class_settings (teacher_id, gname, updated_at) values (gid, gname, now()) on conflict (teacher_id) do update set gname = excluded.gname;
return gid;
end $$;
create or replace function public.my_chat_groups() returns json
language sql stable security definer set search_path = public as $$
select json_build_object('groups', coalesce((select json_agg(json_build_object('id', g.id, 'name', g.name, 'owner_id', g.owner_id, 'owner', p.name, 'mine', g.owner_id = auth.uid(), 'members', (select count(*) from public.chat_group_members m where m.group_id = g.id) + 1) order by g.created_at) from public.chat_groups g join public.profiles p on p.id = g.owner_id where public.ea_in_class(g.id)), '[]'::json), 'closed', coalesce((select json_agg(c.cls) from public.chat_closed c), '[]'::json), 'can_create', exists (select 1 from public.profiles where id = auth.uid() and role = 'teacher') or public.ea_is_admin(), 'super', public.ea_is_super());
$$;
create or replace function public.set_chat_closed(cls uuid, val boolean) returns void
language plpgsql security definer set search_path = public as $$
begin
if not public.ea_is_super() then raise exception 'EA_NOT_SUPER'; end if;
if cls is null then raise exception 'EA_NO_CLASS'; end if;
if val then insert into public.chat_closed (cls, by_id) values (cls, auth.uid()) on conflict do nothing;
else delete from public.chat_closed c where c.cls = set_chat_closed.cls;
end if;
end $$;
revoke all on function public.create_chat_group(text) from public, anon;
revoke all on function public.my_chat_groups() from public, anon;
revoke all on function public.set_chat_closed(uuid, boolean) from public, anon;
grant execute on function public.create_chat_group(text) to authenticated;
grant execute on function public.my_chat_groups() to authenticated;
grant execute on function public.set_chat_closed(uuid, boolean) to authenticated;
select true as v29_kurulum_tamam;
