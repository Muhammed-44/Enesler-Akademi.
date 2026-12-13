alter table public.profiles add column if not exists mute_pokes boolean not null default false;
create or replace function public.set_mute_pokes(val boolean) returns void language plpgsql security definer set search_path = public as $$ begin if auth.uid() is null then raise exception 'EA_NOT_LOGGED_IN'; end if; update public.profiles set mute_pokes = coalesce(val, false) where id = auth.uid(); end $$;
revoke all on function public.set_mute_pokes(boolean) from public, anon;
grant execute on function public.set_mute_pokes(boolean) to authenticated;
create or replace function public.my_mute_pokes() returns boolean language sql stable security definer set search_path = public as $$ select coalesce((select mute_pokes from public.profiles where id = auth.uid()), false) $$;
revoke all on function public.my_mute_pokes() from public, anon;
grant execute on function public.my_mute_pokes() to authenticated;
create or replace function public.ea_notif_mute() returns trigger language plpgsql security definer set search_path = public as $$ begin if new.kind = 'poke' and exists (select 1 from public.profiles where id = new.to_id and mute_pokes) then new.pushed := true; end if; return new; end $$;
drop trigger if exists ea_notif_mute on public.notifs;
create trigger ea_notif_mute before insert on public.notifs for each row execute function public.ea_notif_mute();
alter table public.class_images drop constraint if exists class_images_data_check;
alter table public.class_images add constraint class_images_data_check check (length(data) <= 41000000);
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
      if length(att) > 41000000 then raise exception 'EA_BAD_FILE'; end if;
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
create table if not exists public.class_uploads (id uuid primary key default gen_random_uuid(), owner uuid not null references public.profiles(id) on delete cascade, nparts int not null check (nparts between 1 and 20), created_at timestamptz not null default now());
create table if not exists public.class_upload_parts (upload_id uuid not null references public.class_uploads(id) on delete cascade, idx int not null, data text not null check (length(data) <= 2600000), primary key (upload_id, idx));
alter table public.class_uploads enable row level security;
alter table public.class_upload_parts enable row level security;
revoke all on public.class_uploads from anon, authenticated;
revoke all on public.class_upload_parts from anon, authenticated;
create or replace function public.class_upload_begin(nparts int) returns uuid language plpgsql security definer set search_path = public as $$ declare nid uuid; begin if auth.uid() is null then raise exception 'EA_NOT_LOGGED_IN'; end if; if nparts < 1 or nparts > 20 then raise exception 'EA_BAD_FILE'; end if; delete from public.class_uploads where owner = auth.uid() or created_at < now() - interval '1 day'; insert into public.class_uploads (owner, nparts) values (auth.uid(), nparts) returning id into nid; return nid; end $$;
create or replace function public.class_upload_part(up uuid, i int, d text) returns void language plpgsql security definer set search_path = public as $$ begin if not exists (select 1 from public.class_uploads u where u.id = up and u.owner = auth.uid() and i >= 0 and i < u.nparts) then raise exception 'EA_BAD_FILE'; end if; insert into public.class_upload_parts (upload_id, idx, data) values (up, i, d) on conflict (upload_id, idx) do update set data = excluded.data; end $$;
create or replace function public.send_class_file(up uuid, msg text, att_name text default null, cls uuid default null) returns bigint language plpgsql security definer set search_path = public as $$ declare n int; c int; att text; r bigint; begin select nparts into n from public.class_uploads where id = up and owner = auth.uid(); if n is null then raise exception 'EA_BAD_FILE'; end if; select count(*), string_agg(data, '' order by idx) into c, att from public.class_upload_parts where upload_id = up; if c <> n then raise exception 'EA_BAD_FILE'; end if; delete from public.class_uploads where id = up; r := public.send_class_message3(msg, att, att_name, cls); return r; end $$;
revoke all on function public.class_upload_begin(int) from public, anon;
revoke all on function public.class_upload_part(uuid, int, text) from public, anon;
revoke all on function public.send_class_file(uuid, text, text, uuid) from public, anon;
grant execute on function public.class_upload_begin(int) to authenticated;
grant execute on function public.class_upload_part(uuid, int, text) to authenticated;
grant execute on function public.send_class_file(uuid, text, text, uuid) to authenticated;
select true as v12_kurulum_tamam;
