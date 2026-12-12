alter table public.class_messages add column if not exists has_img boolean not null default false;
alter table public.class_messages add column if not exists pinned_at timestamptz;
alter table public.class_messages add column if not exists pinned_by uuid;
alter table public.class_messages drop constraint if exists class_messages_body_check;
alter table public.class_messages add constraint class_messages_body_check check (length(body) <= 500);

create table if not exists public.class_images ( msg_id bigint primary key references public.class_messages(id) on delete cascade, teacher_id uuid not null, data text not null check (length(data) <= 700000) );
alter table public.class_images enable row level security;
drop policy if exists "class images read" on public.class_images;
create policy "class images read" on public.class_images for select to authenticated using (teacher_id = auth.uid() or public.ea_is_admin() or exists (select 1 from public.profiles p where p.id = auth.uid() and p.teacher_id = class_images.teacher_id));
revoke all on public.class_images from anon, authenticated;
grant select on public.class_images to authenticated;

create table if not exists public.class_msg_hidden ( user_id uuid not null references public.profiles(id) on delete cascade, msg_id bigint not null references public.class_messages(id) on delete cascade, primary key (user_id, msg_id) );
alter table public.class_msg_hidden enable row level security;
drop policy if exists "hidden own" on public.class_msg_hidden;
create policy "hidden own" on public.class_msg_hidden for select to authenticated using (user_id = auth.uid());
revoke all on public.class_msg_hidden from anon, authenticated;
grant select on public.class_msg_hidden to authenticated;

create or replace function public.send_class_message2(msg text, img text default null, cls uuid default null) returns bigint
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare me public.profiles; target uuid; nid bigint; role_out text;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.id is null then raise exception 'EA_NO_PROFILE'; end if;
  if exists (select 1 from public.bans where user_id = me.id and until > now()) then raise exception 'EA_BANNED'; end if;
  role_out := me.role;
  if cls is not null and public.ea_is_admin() then
    if not exists (select 1 from public.profiles where id = cls and role = 'teacher') then raise exception 'EA_NO_CLASS'; end if;
    target := cls;
    if cls <> me.id then role_out := 'admin'; end if;
  elsif me.role = 'teacher' then target := me.id;
  else target := me.teacher_id;
  end if;
  if target is null then raise exception 'EA_NO_CLASS'; end if;
  msg := left(coalesce(trim(msg), ''), 500);
  if msg = '' and img is null then raise exception 'EA_EMPTY'; end if;
  if img is not null and (length(img) > 700000 or img !~ '^data:image/(jpeg|png|webp);base64,') then raise exception 'EA_BAD_IMAGE'; end if;
  if exists (select 1 from public.class_messages where sender_id = me.id and created_at > now() - interval '2 seconds') then raise exception 'EA_TOO_FAST'; end if;
  insert into public.class_messages (teacher_id, sender_id, sender_name, sender_username, sender_role, body, has_img) values (target, me.id, me.name, me.username, role_out, msg, img is not null) returning id into nid;
  if img is not null then insert into public.class_images (msg_id, teacher_id, data) values (nid, target, img); end if;
  return nid;
end $$;

create or replace function public.pin_class_message(mid bigint, pin boolean) returns void
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare t uuid;
begin
  select teacher_id into t from public.class_messages where id = mid;
  if t is null then raise exception 'EA_NOT_FOUND'; end if;
  if not (t = auth.uid() or public.ea_is_admin()) then raise exception 'EA_NOT_ALLOWED'; end if;
  update public.class_messages set pinned_at = case when pin then now() else null end, pinned_by = case when pin then auth.uid() else null end where id = mid;
end $$;

create or replace function public.hide_class_message(mid bigint) returns void
language sql security definer set search_path = public as $$
  insert into public.class_msg_hidden (user_id, msg_id) select auth.uid(), id from public.class_messages where id = mid on conflict do nothing;
$$;

revoke all on function public.send_class_message2(text, text, uuid) from public, anon;
revoke all on function public.pin_class_message(bigint, boolean) from public, anon;
revoke all on function public.hide_class_message(bigint) from public, anon;
grant execute on function public.send_class_message2(text, text, uuid) to authenticated;
grant execute on function public.pin_class_message(bigint, boolean) to authenticated;
grant execute on function public.hide_class_message(bigint) to authenticated;

alter table public.class_images add column if not exists name text;
alter table public.class_images add column if not exists mime text;
alter table public.class_images drop constraint if exists class_images_data_check;
alter table public.class_images add constraint class_images_data_check check (length(data) <= 2900000);
alter table public.class_messages add column if not exists file_name text;
alter table public.class_messages add column if not exists file_mime text;

create table if not exists public.class_settings ( teacher_id uuid primary key references public.profiles(id) on delete cascade, admins_only boolean not null default false, updated_at timestamptz not null default now() );
alter table public.class_settings add column if not exists gname text;
alter table public.class_settings add column if not exists glogo text;
alter table public.class_settings drop constraint if exists class_settings_gname_check;
alter table public.class_settings add constraint class_settings_gname_check check (gname is null or length(gname) <= 40);
alter table public.class_settings drop constraint if exists class_settings_glogo_check;
alter table public.class_settings add constraint class_settings_glogo_check check (glogo is null or (length(glogo) <= 200000 and glogo ~ '^data:image/(jpeg|png|webp);base64,'));
alter table public.class_settings enable row level security;
drop policy if exists "class settings read" on public.class_settings;
create policy "class settings read" on public.class_settings for select to authenticated using (teacher_id = auth.uid() or public.ea_is_admin() or exists (select 1 from public.profiles p where p.id = auth.uid() and p.teacher_id = class_settings.teacher_id));
revoke all on public.class_settings from anon, authenticated;
grant select on public.class_settings to authenticated;

create table if not exists public.class_mutes ( teacher_id uuid not null references public.profiles(id) on delete cascade, user_id uuid not null references public.profiles(id) on delete cascade, until timestamptz not null, by_id uuid, primary key (teacher_id, user_id) );
alter table public.class_mutes enable row level security;
drop policy if exists "class mutes read" on public.class_mutes;
create policy "class mutes read" on public.class_mutes for select to authenticated using (teacher_id = auth.uid() or user_id = auth.uid() or public.ea_is_admin() or exists (select 1 from public.profiles p where p.id = auth.uid() and p.teacher_id = class_mutes.teacher_id));
revoke all on public.class_mutes from anon, authenticated;
grant select on public.class_mutes to authenticated;

create or replace function public.ea_can_mod(cls uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select cls is not null and (cls = auth.uid() or public.ea_is_admin());
$$;

create or replace function public.send_class_message3(msg text, att text default null, att_name text default null, cls uuid default null) returns bigint
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare me public.profiles; target uuid; nid bigint; role_out text; is_img boolean := false; fmime text; fname text; u record; n int := 0;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.id is null then raise exception 'EA_NO_PROFILE'; end if;
  if exists (select 1 from public.bans where user_id = me.id and until > now()) then raise exception 'EA_BANNED'; end if;
  role_out := me.role;
  if cls is not null and public.ea_is_admin() then
    if not exists (select 1 from public.profiles where id = cls and role = 'teacher') then raise exception 'EA_NO_CLASS'; end if;
    target := cls;
    if cls <> me.id then role_out := 'admin'; end if;
  elsif me.role = 'teacher' then target := me.id;
  else target := me.teacher_id;
  end if;
  if target is null then raise exception 'EA_NO_CLASS'; end if;
  if not public.ea_can_mod(target) then
    if exists (select 1 from public.class_settings where teacher_id = target and admins_only) then raise exception 'EA_ADMINS_ONLY'; end if;
    if exists (select 1 from public.class_mutes where teacher_id = target and user_id = me.id and until > now()) then raise exception 'EA_MUTED'; end if;
  end if;
  msg := left(coalesce(trim(msg), ''), 500);
  if msg = '' and att is null then raise exception 'EA_EMPTY'; end if;
  if att is not null then
    if att ~ '^data:image/(jpeg|png|webp);base64,' then
      if length(att) > 700000 then raise exception 'EA_BAD_FILE'; end if;
      is_img := true;
    elsif att ~ '^data:(application/pdf|application/msword|application/vnd\.openxmlformats-officedocument\.[a-z.]+|application/vnd\.ms-excel|application/vnd\.ms-powerpoint|text/plain|application/zip|application/x-zip-compressed|audio/[a-z0-9.+-]+);base64,' then
      if length(att) > 2900000 then raise exception 'EA_BAD_FILE'; end if;
      fmime := substring(att from '^data:([^;]+);');
      fname := left(regexp_replace(coalesce(nullif(trim(att_name), ''), 'dosya'), '[\\/<>:"|?*]', '_', 'g'), 120);
    else raise exception 'EA_BAD_FILE';
    end if;
  end if;
  if exists (select 1 from public.class_messages where sender_id = me.id and created_at > now() - interval '2 seconds') then raise exception 'EA_TOO_FAST'; end if;
  insert into public.class_messages (teacher_id, sender_id, sender_name, sender_username, sender_role, body, has_img, file_name, file_mime) values (target, me.id, me.name, me.username, role_out, msg, is_img, fname, fmime) returning id into nid;
  if att is not null then insert into public.class_images (msg_id, teacher_id, data, name, mime) values (nid, target, att, fname, coalesce(fmime, substring(att from '^data:([^;]+);'))); end if;
  for u in select distinct p.id from public.profiles p where p.username in (select lower(m[1]) from regexp_matches(msg, '@([A-Za-z0-9._]{3,20})', 'g') as m) and p.id <> me.id and (p.id = target or p.teacher_id = target or public.ea_is_admin_id(p.id)) loop
    n := n + 1;
    exit when n > 10;
    insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (u.id, me.id, 'mention', me.username, me.name, left(msg, 80));
  end loop;
  return nid;
end $$;

create or replace function public.send_class_message2(msg text, img text default null, cls uuid default null) returns bigint
language sql security definer set search_path = public as $$
  select public.send_class_message3(msg, img, null, cls);
$$;

create or replace function public.class_members(cls uuid) returns table (id uuid, username text, name text, role text, muted_until timestamptz)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_variable
begin
  if not (public.ea_can_mod(cls) or exists (select 1 from public.profiles p where p.id = auth.uid() and p.teacher_id = cls)) then raise exception 'EA_NOT_ALLOWED'; end if;
  return query select p.id, p.username, p.name, case when p.id = cls then 'teacher' else p.role end, (select m.until from public.class_mutes m where m.teacher_id = cls and m.user_id = p.id and m.until > now()) from public.profiles p where p.id = cls or p.teacher_id = cls order by (p.id = cls) desc, p.name;
end $$;

create or replace function public.set_class_admins_only(cls uuid, val boolean) returns void
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
begin
  if not public.ea_can_mod(cls) then raise exception 'EA_NOT_ALLOWED'; end if;
  insert into public.class_settings (teacher_id, admins_only, updated_at) values (cls, val, now()) on conflict (teacher_id) do update set admins_only = excluded.admins_only, updated_at = now();
end $$;

create or replace function public.mute_class_member(cls uuid, uid uuid, minutes integer) returns void
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
begin
  if not public.ea_can_mod(cls) then raise exception 'EA_NOT_ALLOWED'; end if;
  if uid = cls or public.ea_is_admin_id(uid) then raise exception 'EA_NOT_ALLOWED'; end if;
  if coalesce(minutes, 0) <= 0 then delete from public.class_mutes where teacher_id = cls and user_id = uid; return; end if;
  if not exists (select 1 from public.profiles where id = uid and teacher_id = cls) then raise exception 'EA_NO_USER'; end if;
  insert into public.class_mutes (teacher_id, user_id, until, by_id) values (cls, uid, now() + make_interval(mins => least(minutes, 10080)), auth.uid()) on conflict (teacher_id, user_id) do update set until = excluded.until, by_id = excluded.by_id;
end $$;

create or replace function public.add_class_member(cls uuid, uname text) returns text
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare t public.profiles; me public.profiles;
begin
  if not public.ea_can_mod(cls) then raise exception 'EA_NOT_ALLOWED'; end if;
  if not exists (select 1 from public.profiles where id = cls and role = 'teacher') then raise exception 'EA_NO_CLASS'; end if;
  select * into t from public.profiles where username = lower(trim(both '@ ' from uname));
  if t.id is null then raise exception 'EA_NO_USER'; end if;
  if t.role = 'teacher' then raise exception 'EA_IS_TEACHER'; end if;
  if t.teacher_id = cls then raise exception 'EA_ALREADY'; end if;
  update public.profiles set teacher_id = cls where id = t.id;
  select * into me from public.profiles where id = auth.uid();
  insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (t.id, me.id, 'class_add', me.username, me.name, (select name from public.profiles where id = cls));
  return t.name;
end $$;

create or replace function public.remove_class_member(cls uuid, uid uuid) returns void
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
begin
  if not public.ea_can_mod(cls) then raise exception 'EA_NOT_ALLOWED'; end if;
  if uid = cls then raise exception 'EA_NOT_ALLOWED'; end if;
  update public.profiles set teacher_id = null where id = uid and teacher_id = cls;
  delete from public.class_mutes where teacher_id = cls and user_id = uid;
end $$;

create or replace function public.admin_send_class_message(cls uuid, msg text) returns bigint
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare me public.profiles; nid bigint;
begin
  if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
  select * into me from public.profiles where id = auth.uid();
  if not exists (select 1 from public.profiles where id = cls and role = 'teacher') then raise exception 'EA_NO_CLASS'; end if;
  if coalesce(trim(msg), '') = '' then raise exception 'EA_EMPTY'; end if;
  if exists (select 1 from public.class_messages where sender_id = me.id and created_at > now() - interval '2 seconds') then raise exception 'EA_TOO_FAST'; end if;
  insert into public.class_messages (teacher_id, sender_id, sender_name, sender_username, sender_role, body) values (cls, me.id, me.name, me.username, 'admin', left(trim(msg), 500)) returning id into nid;
  return nid;
end $$;

create or replace function public.set_class_info(cls uuid, gname text, glogo text) returns void
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
begin
  if not public.ea_can_mod(cls) then raise exception 'EA_NOT_ALLOWED'; end if;
  gname := nullif(left(trim(coalesce(gname, '')), 40), '');
  if glogo is not null and glogo <> '' and (length(glogo) > 200000 or glogo !~ '^data:image/(jpeg|png|webp);base64,') then raise exception 'EA_BAD_FILE'; end if;
  insert into public.class_settings (teacher_id, gname, glogo, updated_at) values (cls, gname, nullif(glogo, ''), now()) on conflict (teacher_id) do update set gname = excluded.gname, glogo = case when glogo is null then public.class_settings.glogo else excluded.glogo end, updated_at = now();
end $$;

revoke all on function public.ea_can_mod(uuid) from public, anon;
revoke all on function public.send_class_message3(text, text, text, uuid) from public, anon;
revoke all on function public.class_members(uuid) from public, anon;
revoke all on function public.set_class_admins_only(uuid, boolean) from public, anon;
revoke all on function public.mute_class_member(uuid, uuid, integer) from public, anon;
revoke all on function public.add_class_member(uuid, text) from public, anon;
revoke all on function public.remove_class_member(uuid, uuid) from public, anon;
revoke all on function public.set_class_info(uuid, text, text) from public, anon;
grant execute on function public.ea_can_mod(uuid) to authenticated;
grant execute on function public.send_class_message2(text, text, uuid) to authenticated;
grant execute on function public.send_class_message3(text, text, text, uuid) to authenticated;
grant execute on function public.class_members(uuid) to authenticated;
grant execute on function public.set_class_admins_only(uuid, boolean) to authenticated;
grant execute on function public.mute_class_member(uuid, uuid, integer) to authenticated;
grant execute on function public.add_class_member(uuid, text) to authenticated;
grant execute on function public.remove_class_member(uuid, uuid) to authenticated;
grant execute on function public.set_class_info(uuid, text, text) to authenticated;

do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'class_settings') then
    alter publication supabase_realtime add table public.class_settings;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'class_mutes') then
    alter publication supabase_realtime add table public.class_mutes;
  end if;
end $$;

select count(*) >= 0 as v6_kurulum_tamam from public.class_settings;
