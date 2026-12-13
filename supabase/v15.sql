alter table public.profiles drop constraint if exists profiles_username_format;
alter table public.profiles add constraint profiles_username_format check (username ~ '^[A-Za-z0-9._]{3,20}$');
create unique index if not exists profiles_username_lower_key on public.profiles (lower(username));
drop index if exists public.profiles_username_key;
create table if not exists public.admin_roles ( user_id uuid primary key references public.profiles(id) on delete cascade, added_by uuid, created_at timestamptz not null default now() );
create table if not exists public.admin_revoked ( user_id uuid primary key references public.profiles(id) on delete cascade, by_id uuid, created_at timestamptz not null default now() );
create table if not exists public.admin_log ( id bigint generated always as identity primary key, actor uuid, actor_name text, action text not null, target uuid, target_name text, detail text, created_at timestamptz not null default now() );
alter table public.admin_roles enable row level security;
alter table public.admin_revoked enable row level security;
alter table public.admin_log enable row level security;
revoke all on public.admin_roles, public.admin_revoked, public.admin_log from anon, authenticated;
create or replace function public.ea_email_hash(uid uuid) returns text
language sql stable security definer set search_path = public, extensions as $$
  select encode(extensions.digest(lower(trim(u.email)), 'sha256'), 'hex') from auth.users u where u.id = uid;
$$;
create or replace function public.ea_is_super_id(uid uuid) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select coalesce(public.ea_email_hash(uid) = '8239aa214e884411b9803b8598401615d1bffc539a0aae67df132d135777a1fb', false);
$$;
create or replace function public.ea_is_super() returns boolean
language sql stable security definer set search_path = public as $$
  select public.ea_is_super_id(auth.uid());
$$;
create or replace function public.ea_is_producer_id(uid uuid) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select coalesce(public.ea_email_hash(uid) in ('a5582ca7c92ce28b8e0af40944299d0642319a1475ac7e9e1a3caebd96410a76', '43469003ed14baa84e25a0fa6f58cd6021a7d5f51f6dcc37ca08796b9b1e76f5', '97ffab8c13919421efb631cf04731fa1c2d40bdc0a55559f82bc195eea1efb78'), false) and not exists (select 1 from public.admin_revoked r where r.user_id = uid);
$$;
create or replace function public.ea_is_admin_id(uid uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select not public.ea_is_super_id(uid) and (public.ea_is_producer_id(uid) or exists (select 1 from public.admin_roles r where r.user_id = uid));
$$;
create or replace function public.ea_is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select auth.uid() is not null and (public.ea_is_super() or public.ea_is_admin_id(auth.uid()));
$$;
create or replace function public.ea_any_admin_id(uid uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select public.ea_is_super_id(uid) or public.ea_is_admin_id(uid);
$$;
create or replace function public.ea_log(act text, tgt uuid, det text) returns void
language plpgsql security definer set search_path = public as $$
begin
  insert into public.admin_log (actor, actor_name, action, target, target_name, detail)
  values (auth.uid(), (select username from public.profiles where id = auth.uid()), act, tgt, (select username from public.profiles where id = tgt), left(det, 300));
end $$;
create or replace function public.leaderboard()
returns table (id uuid, username text, name text, cls text, points integer, producer boolean)
language sql stable security definer set search_path = public as $$
  select p.id, p.username, p.name, p.cls, p.points, public.ea_is_producer_id(p.id) as producer
    from public.profiles p
   where p.role = 'student' or public.ea_is_producer_id(p.id) or public.ea_is_super_id(p.id)
   order by public.ea_is_producer_id(p.id) desc, p.points desc, p.created_at asc
   limit 200;
$$;
create or replace function public.ea_before_user() returns trigger
language plpgsql security definer set search_path = public, extensions as $$
declare
  m jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  u text;
  r text;
begin
  u := trim(coalesce(m->>'username', ''));
  if u = '' then
    u := 'u' || substr(replace(new.id::text, '-', ''), 1, 10);
  end if;
  if u !~ '^[A-Za-z0-9._]{3,20}$' then
    raise exception 'EA_USERNAME_FORMAT';
  end if;
  if exists (select 1 from public.profiles where lower(username) = lower(u)) then
    raise exception 'EA_USERNAME_TAKEN';
  end if;
  r := case
         when m->>'role' = 'teacher'
          and encode(extensions.digest(coalesce(m->>'tkey', ''), 'sha256'), 'hex')
              = '6dda81d80d724e57af83ad4c70b98eb7603412a8ab99ac9058b533d26b6a8feb'
         then 'teacher' else 'student' end;
  new.raw_user_meta_data := (m - 'tkey') || jsonb_build_object('username', u, 'role', r);
  return new;
end $$;
create or replace function public.username_available(u text) returns boolean
language sql stable security definer set search_path = public as $$
  select trim(u) ~ '^[A-Za-z0-9._]{3,20}$'
     and not exists (select 1 from public.profiles where lower(username) = lower(trim(u)));
$$;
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
  if exists (select 1 from public.pokes
              where from_id = me.id and to_id = t.id
                and created_at > now() - interval '2 minutes') then
    raise exception 'EA_TOO_SOON';
  end if;
  if (select count(*) from public.pokes
       where from_id = me.id and created_at > now() - interval '1 hour') >= 30 then
    raise exception 'EA_LIMIT';
  end if;
  insert into public.pokes (from_id, to_id, from_username, from_name)
  values (me.id, t.id, me.username, me.name);
  return t.name;
end $$;
create or replace function public.friend_request(target text) returns text
language plpgsql security definer set search_path = public as $$
declare me public.profiles; t public.profiles; f public.friendships;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.id is null then raise exception 'EA_NO_PROFILE'; end if;
  select * into t from public.profiles where lower(username) = lower(trim(both '@ ' from target));
  if t.id is null then raise exception 'EA_NO_USER'; end if;
  if t.id = me.id then raise exception 'EA_SELF'; end if;
  select * into f from public.friendships
   where least(a, b) = least(me.id, t.id) and greatest(a, b) = greatest(me.id, t.id);
  if f.id is not null then
    if f.status = 'accepted' then return 'already'; end if;
    if f.a = t.id then
      update public.friendships set status = 'accepted' where id = f.id;
      insert into public.notifs (to_id, from_id, kind, from_username, from_name)
      values (t.id, me.id, 'friend_ok', me.username, me.name);
      return 'accepted';
    end if;
    return 'pending';
  end if;
  insert into public.friendships (a, b) values (me.id, t.id);
  insert into public.notifs (to_id, from_id, kind, from_username, from_name)
  values (t.id, me.id, 'friend_req', me.username, me.name);
  return 'sent';
end $$;
create or replace function public.add_class_member(cls uuid, uname text) returns text
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare t public.profiles; me public.profiles;
begin
  if not public.ea_can_mod(cls) then raise exception 'EA_NOT_ALLOWED'; end if;
  if not exists (select 1 from public.profiles where id = cls and role = 'teacher') then raise exception 'EA_NO_CLASS'; end if;
  select * into t from public.profiles where lower(username) = lower(trim(both '@ ' from uname));
  if t.id is null then raise exception 'EA_NO_USER'; end if;
  if t.role = 'teacher' then raise exception 'EA_IS_TEACHER'; end if;
  if t.teacher_id = cls then raise exception 'EA_ALREADY'; end if;
  update public.profiles set teacher_id = cls where id = t.id;
  select * into me from public.profiles where id = auth.uid();
  insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (t.id, me.id, 'class_add', me.username, me.name, (select name from public.profiles where id = cls));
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
  if (select count(*) from public.follows where follower = me.id and created_at > now() - interval '1 hour') >= 60 then raise exception 'EA_LIMIT'; end if;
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
  if exists (select 1 from public.game_rooms where host = me.id and created_at > now() - interval '15 seconds') then raise exception 'EA_TOO_SOON'; end if;
  update public.game_rooms set status = 'declined' where host = me.id and status = 'invited';
  insert into public.game_rooms (host, guest, game, seed) values (me.id, t.id, 'duel', floor(random() * 2000000000)::int) returning id into rid;
  insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (t.id, me.id, 'game_inv', me.username, me.name, rid::text);
  return rid;
end $$;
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
    elsif att ~ '^data:[a-z0-9.+-]+/[a-z0-9.+-]+;base64,' and att !~ '^data:(text/html|text/javascript|text/x-sh|application/xhtml|image/svg|application/javascript|application/x-javascript|application/ecmascript|application/x-msdownload|application/x-msdos-program|application/x-msi|application/x-ms-installer|application/vnd\.android\.package-archive|application/java-archive|application/x-sh|application/x-bat|application/x-executable|application/x-dosexec)' and lower(coalesce(att_name, '')) !~ '\.(apk|aab|exe|bat|cmd|com|msi|scr|vbs|vbe|js|mjs|jar|sh|htm|html|xhtml|svg|ps1|lnk|dll|hta|reg|wsf)$' then
      if length(att) > 41000000 then raise exception 'EA_BAD_FILE'; end if;
      fmime := substring(att from '^data:([^;]+);');
      fname := left(regexp_replace(coalesce(nullif(trim(att_name), ''), 'dosya'), '[\\/<>:"|?*]', '_', 'g'), 120);
    else raise exception 'EA_BAD_FILE';
    end if;
  end if;
  if exists (select 1 from public.class_messages where sender_id = me.id and created_at > now() - interval '2 seconds') then raise exception 'EA_TOO_FAST'; end if;
  insert into public.class_messages (teacher_id, sender_id, sender_name, sender_username, sender_role, body, has_img, file_name, file_mime) values (target, me.id, me.name, me.username, role_out, msg, is_img, fname, fmime) returning id into nid;
  if att is not null then insert into public.class_images (msg_id, teacher_id, data, name, mime) values (nid, target, att, fname, coalesce(fmime, substring(att from '^data:([^;]+);'))); end if;
  for u in select distinct p.id from public.profiles p where lower(p.username) in (select lower(m[1]) from regexp_matches(msg, '@([A-Za-z0-9._]{3,20})', 'g') as m) and p.id <> me.id and (p.id = target or p.teacher_id = target or public.ea_is_admin_id(p.id)) loop
    n := n + 1;
    exit when n > 10;
    insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (u.id, me.id, 'mention', me.username, me.name, left(msg, 80));
  end loop;
  return nid;
end $$;
create or replace function public.admin_ban(uid uuid, days integer, why text) returns timestamptz
language plpgsql security definer set search_path = public as $$
declare t timestamptz;
begin
  if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
  if days < 1 or days > 7 then raise exception 'EA_BAD_DAYS'; end if;
  if coalesce(trim(why), '') = '' then raise exception 'EA_NO_REASON'; end if;
  if uid = auth.uid() or public.ea_is_super_id(uid) then raise exception 'EA_ADMIN_TARGET'; end if;
  if public.ea_is_admin_id(uid) and not public.ea_is_super() then raise exception 'EA_ADMIN_TARGET'; end if;
  t := now() + days * interval '1 day';
  insert into public.bans (user_id, until, reason, by_id) values (uid, t, left(trim(why), 500), auth.uid())
  on conflict (user_id) do update set until = excluded.until, reason = excluded.reason, by_id = excluded.by_id, created_at = now();
  begin
    update auth.users set banned_until = t where id = uid;
  exception when others then null;
  end;
  perform public.ea_log('ban', uid, days || ' gun: ' || trim(why));
  return t;
end $$;
create or replace function public.admin_unban(uid uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
  delete from public.bans where user_id = uid;
  begin
    update auth.users set banned_until = null where id = uid;
  exception when others then null;
  end;
  perform public.ea_log('unban', uid, null);
end $$;
drop function if exists public.admin_users();
create or replace function public.admin_users()
returns table (id uuid, username text, name text, role text, cls text, email text, created_at timestamptz, last_sign_in_at timestamptz, points integer, admin boolean, ban_until timestamptz, ban_reason text, is_super boolean)
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
  return query
  select p.id, p.username, p.name, p.role, p.cls, u.email::text, p.created_at, u.last_sign_in_at, p.points,
         public.ea_any_admin_id(p.id),
         case when b.until > now() then b.until end, case when b.until > now() then b.reason end,
         public.ea_is_super_id(p.id)
    from public.profiles p
    join auth.users u on u.id = p.id
    left join public.bans b on b.user_id = p.id
   order by public.ea_is_super_id(p.id) desc, public.ea_any_admin_id(p.id) desc, p.created_at desc;
end $$;
create or replace function public.delete_class_message(mid bigint) returns void
language plpgsql security definer set search_path = public as $$
declare m public.class_messages;
begin
  select * into m from public.class_messages where id = mid;
  if m.id is null then return; end if;
  if m.teacher_id = auth.uid() or m.sender_id = auth.uid() then
    delete from public.class_messages where id = mid;
  elsif public.ea_is_admin() then
    delete from public.class_messages where id = mid;
    perform public.ea_log('msg_delete', m.sender_id, left(coalesce(m.body, ''), 120));
  end if;
end $$;
create or replace function public.am_i_super() returns boolean
language sql stable security definer set search_path = public as $$
  select public.ea_is_super();
$$;
create or replace function public.super_init() returns boolean
language plpgsql security definer set search_path = public as $$
declare me public.profiles;
begin
  if not public.ea_is_super() then return false; end if;
  select * into me from public.profiles where id = auth.uid();
  if me.id is not null and me.name <> 'Enesler Akademi' then
    update public.profiles set name = 'Enesler Akademi', points = 0 where id = me.id;
    if not exists (select 1 from public.profiles where lower(username) = 'eneslerakademi' and id <> me.id) then
      update public.profiles set username = 'EneslerAkademi' where id = me.id;
    end if;
  end if;
  return true;
end $$;
create or replace function public.super_set_admin(uid uuid, val boolean) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.ea_is_super() then raise exception 'EA_NOT_SUPER'; end if;
  if uid is null or public.ea_is_super_id(uid) then raise exception 'EA_ADMIN_TARGET'; end if;
  if not exists (select 1 from public.profiles where id = uid) then raise exception 'EA_NO_USER'; end if;
  if val then
    delete from public.admin_revoked where user_id = uid;
    if not public.ea_is_producer_id(uid) then
      insert into public.admin_roles (user_id, added_by) values (uid, auth.uid()) on conflict do nothing;
    end if;
    delete from public.bans where user_id = uid;
    perform public.ea_log('admin_add', uid, null);
  else
    delete from public.admin_roles where user_id = uid;
    if coalesce(public.ea_email_hash(uid) in ('a5582ca7c92ce28b8e0af40944299d0642319a1475ac7e9e1a3caebd96410a76', '43469003ed14baa84e25a0fa6f58cd6021a7d5f51f6dcc37ca08796b9b1e76f5', '97ffab8c13919421efb631cf04731fa1c2d40bdc0a55559f82bc195eea1efb78'), false) then
      insert into public.admin_revoked (user_id, by_id) values (uid, auth.uid()) on conflict do nothing;
    end if;
    perform public.ea_log('admin_remove', uid, null);
  end if;
end $$;
create or replace function public.super_rename_user(uid uuid, newname text) returns text
language plpgsql security definer set search_path = public as $$
declare old text; n text := trim(both '@ ' from coalesce(newname, ''));
begin
  if not public.ea_is_super() then raise exception 'EA_NOT_SUPER'; end if;
  if n !~ '^[A-Za-z0-9._]{3,20}$' then raise exception 'EA_USERNAME_FORMAT'; end if;
  select username into old from public.profiles where id = uid;
  if old is null then raise exception 'EA_NO_USER'; end if;
  if exists (select 1 from public.profiles where lower(username) = lower(n) and id <> uid) then raise exception 'EA_USERNAME_TAKEN'; end if;
  update public.profiles set username = n where id = uid;
  perform public.ea_log('rename', uid, old || ' -> ' || n);
  return n;
end $$;
create or replace function public.admin_user_follows(uid uuid)
returns table (fid bigint, dir text, status text, other uuid, username text, name text)
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.ea_is_super() then raise exception 'EA_NOT_SUPER'; end if;
  return query
  select f.id, case when f.followee = uid then 'follower' else 'following' end, f.status, p.id, p.username, p.name
    from public.follows f
    join public.profiles p on p.id = case when f.followee = uid then f.follower else f.followee end
   where f.followee = uid or f.follower = uid
   order by f.created_at desc;
end $$;
create or replace function public.admin_remove_follow(fid bigint) returns void
language plpgsql security definer set search_path = public as $$
declare f public.follows;
begin
  if not public.ea_is_super() then raise exception 'EA_NOT_SUPER'; end if;
  select * into f from public.follows where id = fid;
  if f.id is null then return; end if;
  delete from public.follows where id = fid;
  perform public.ea_log('follow_remove', f.followee, (select username from public.profiles where id = f.follower) || ' -> ' || (select username from public.profiles where id = f.followee));
end $$;
create or replace function public.admin_log_list()
returns table (id bigint, actor_name text, action text, target_name text, detail text, created_at timestamptz, actor_super boolean)
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
  return query
  select l.id, l.actor_name, l.action, l.target_name, l.detail, l.created_at, public.ea_is_super_id(l.actor)
    from public.admin_log l order by l.created_at desc limit 200;
end $$;
revoke all on function public.ea_email_hash(uuid) from public, anon;
revoke all on function public.ea_is_super_id(uuid) from public, anon;
revoke all on function public.ea_is_super() from public, anon;
revoke all on function public.ea_is_producer_id(uuid) from public, anon;
revoke all on function public.ea_any_admin_id(uuid) from public, anon;
revoke all on function public.ea_log(text, uuid, text) from public, anon;
revoke all on function public.admin_users() from public, anon;
revoke all on function public.am_i_super() from public, anon;
revoke all on function public.super_init() from public, anon;
revoke all on function public.super_set_admin(uuid, boolean) from public, anon;
revoke all on function public.super_rename_user(uuid, text) from public, anon;
revoke all on function public.admin_user_follows(uuid) from public, anon;
revoke all on function public.admin_remove_follow(bigint) from public, anon;
revoke all on function public.admin_log_list() from public, anon;
grant execute on function public.ea_is_super() to authenticated;
grant execute on function public.admin_users() to authenticated;
grant execute on function public.am_i_super() to authenticated;
grant execute on function public.super_init() to authenticated;
grant execute on function public.super_set_admin(uuid, boolean) to authenticated;
grant execute on function public.super_rename_user(uuid, text) to authenticated;
grant execute on function public.admin_user_follows(uuid) to authenticated;
grant execute on function public.admin_remove_follow(bigint) to authenticated;
grant execute on function public.admin_log_list() to authenticated;
select true as v15_kurulum_tamam;
