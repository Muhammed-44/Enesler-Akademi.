create or replace function public.ea_is_admin() returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select exists (
    select 1 from auth.users u
     where u.id = auth.uid()
       and encode(extensions.digest(lower(trim(u.email)), 'sha256'), 'hex') in (
         'a5582ca7c92ce28b8e0af40944299d0642319a1475ac7e9e1a3caebd96410a76',
         '43469003ed14baa84e25a0fa6f58cd6021a7d5f51f6dcc37ca08796b9b1e76f5',
         '97ffab8c13919421efb631cf04731fa1c2d40bdc0a55559f82bc195eea1efb78'));
$$;

create or replace function public.ea_is_admin_id(uid uuid) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select exists (
    select 1 from auth.users u
     where u.id = uid
       and encode(extensions.digest(lower(trim(u.email)), 'sha256'), 'hex') in (
         'a5582ca7c92ce28b8e0af40944299d0642319a1475ac7e9e1a3caebd96410a76',
         '43469003ed14baa84e25a0fa6f58cd6021a7d5f51f6dcc37ca08796b9b1e76f5',
         '97ffab8c13919421efb631cf04731fa1c2d40bdc0a55559f82bc195eea1efb78'));
$$;

alter table public.profiles add column if not exists points integer not null default 0;
alter table public.profiles add column if not exists points_at timestamptz;

create or replace function public.set_points(p integer) returns void
language sql security definer set search_path = public as $$
  update public.profiles set points = least(greatest(coalesce(p, 0), 0), 5000000), points_at = now()
   where id = auth.uid();
$$;

create or replace function public.leaderboard()
returns table (id uuid, username text, name text, cls text, points integer, producer boolean)
language sql stable security definer set search_path = public as $$
  select p.id, p.username, p.name, p.cls, p.points, public.ea_is_admin_id(p.id) as producer
    from public.profiles p
   where p.role = 'student' or public.ea_is_admin_id(p.id)
   order by public.ea_is_admin_id(p.id) desc, p.points desc, p.created_at asc
   limit 200;
$$;

create table if not exists public.friendships (
  id          bigint generated always as identity primary key,
  a           uuid not null references public.profiles(id) on delete cascade,
  b           uuid not null references public.profiles(id) on delete cascade,
  status      text not null default 'pending' check (status in ('pending','accepted')),
  created_at  timestamptz not null default now(),
  check (a <> b)
);
create unique index if not exists friendships_pair on public.friendships (least(a, b), greatest(a, b));
alter table public.friendships enable row level security;
drop policy if exists "friendships read" on public.friendships;
create policy "friendships read" on public.friendships for select to authenticated
  using (a = auth.uid() or b = auth.uid());
grant select on public.friendships to authenticated;

create table if not exists public.notifs (
  id             bigint generated always as identity primary key,
  to_id          uuid not null references public.profiles(id) on delete cascade,
  from_id        uuid references public.profiles(id) on delete cascade,
  kind           text not null,
  from_username  text,
  from_name      text,
  extra          text,
  pushed         boolean not null default false,
  created_at     timestamptz not null default now()
);
create index if not exists notifs_from_idx on public.notifs (from_id, pushed, created_at);
alter table public.notifs enable row level security;
drop policy if exists "notifs read" on public.notifs;
create policy "notifs read" on public.notifs for select to authenticated using (to_id = auth.uid());
grant select on public.notifs to authenticated;

create or replace function public.ea_notif_poke() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.notifs (to_id, from_id, kind, from_username, from_name)
  values (new.to_id, new.from_id, 'poke', new.from_username, new.from_name);
  return new;
end $$;
drop trigger if exists ea_notif_poke on public.pokes;
create trigger ea_notif_poke after insert on public.pokes for each row execute function public.ea_notif_poke();

create or replace function public.ea_notif_homework() returns trigger
language plpgsql security definer set search_path = public as $$
declare t public.profiles;
begin
  select * into t from public.profiles where id = new.teacher_id;
  insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra)
  values (new.student_id, new.teacher_id, 'homework', t.username, t.name, new.title);
  return new;
end $$;
drop trigger if exists ea_notif_homework on public.homework;
create trigger ea_notif_homework after insert on public.homework for each row execute function public.ea_notif_homework();

create or replace function public.friend_request(target text) returns text
language plpgsql security definer set search_path = public as $$
declare me public.profiles; t public.profiles; f public.friendships;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.id is null then raise exception 'EA_NO_PROFILE'; end if;
  select * into t from public.profiles where username = lower(trim(both '@ ' from target));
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

create or replace function public.friend_respond(fid bigint, accept boolean) returns void
language plpgsql security definer set search_path = public as $$
declare me public.profiles; f public.friendships;
begin
  select * into me from public.profiles where id = auth.uid();
  select * into f from public.friendships where id = fid and b = auth.uid() and status = 'pending';
  if f.id is null then return; end if;
  if accept then
    update public.friendships set status = 'accepted' where id = fid;
    insert into public.notifs (to_id, from_id, kind, from_username, from_name)
    values (f.a, me.id, 'friend_ok', me.username, me.name);
  else
    delete from public.friendships where id = fid;
  end if;
end $$;

create or replace function public.friend_remove(fid bigint) returns void
language sql security definer set search_path = public as $$
  delete from public.friendships where id = fid and (a = auth.uid() or b = auth.uid());
$$;

create or replace function public.friends_list()
returns table (id bigint, other uuid, username text, name text, cls text, points integer, status text, incoming boolean, producer boolean)
language sql stable security definer set search_path = public as $$
  select f.id, p.id, p.username, p.name, p.cls, p.points, f.status, (f.b = auth.uid() and f.status = 'pending'),
         public.ea_is_admin_id(p.id)
    from public.friendships f
    join public.profiles p on p.id = case when f.a = auth.uid() then f.b else f.a end
   where f.a = auth.uid() or f.b = auth.uid()
   order by f.status desc, p.name;
$$;

create table if not exists public.push_subs (
  id          bigint generated always as identity primary key,
  user_id     uuid not null references public.profiles(id) on delete cascade,
  endpoint    text not null unique,
  p256dh      text not null,
  auth        text not null,
  created_at  timestamptz not null default now()
);
alter table public.push_subs enable row level security;
drop policy if exists "push own" on public.push_subs;
create policy "push own" on public.push_subs for select to authenticated using (user_id = auth.uid());
grant select on public.push_subs to authenticated;

create or replace function public.save_push(p_endpoint text, p_p256dh text, p_auth text) returns void
language sql security definer set search_path = public as $$
  insert into public.push_subs (user_id, endpoint, p256dh, auth)
  values (auth.uid(), p_endpoint, p_p256dh, p_auth)
  on conflict (endpoint) do update set user_id = auth.uid(), p256dh = excluded.p256dh, auth = excluded.auth;
$$;

create or replace function public.drop_push(p_endpoint text) returns void
language sql security definer set search_path = public as $$
  delete from public.push_subs where endpoint = p_endpoint and user_id = auth.uid();
$$;

create table if not exists public.bans (
  user_id     uuid primary key references public.profiles(id) on delete cascade,
  until       timestamptz not null,
  reason      text not null,
  by_id       uuid references public.profiles(id) on delete set null,
  created_at  timestamptz not null default now()
);
alter table public.bans enable row level security;

create or replace function public.my_ban() returns table (until timestamptz, reason text)
language sql stable security definer set search_path = public as $$
  select b.until, b.reason from public.bans b where b.user_id = auth.uid() and b.until > now();
$$;

create or replace function public.email_ban(m text) returns table (until timestamptz, reason text)
language sql stable security definer set search_path = public as $$
  select b.until, b.reason from public.bans b
    join auth.users u on u.id = b.user_id
   where lower(u.email) = lower(trim(m)) and b.until > now();
$$;

create or replace function public.am_i_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select public.ea_is_admin();
$$;

create or replace function public.admin_users()
returns table (id uuid, username text, name text, role text, cls text, email text, created_at timestamptz,
               last_sign_in_at timestamptz, points integer, admin boolean, ban_until timestamptz, ban_reason text)
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
  return query
  select p.id, p.username, p.name, p.role, p.cls, u.email::text, p.created_at, u.last_sign_in_at, p.points,
         public.ea_is_admin_id(p.id),
         case when b.until > now() then b.until end, case when b.until > now() then b.reason end
    from public.profiles p
    join auth.users u on u.id = p.id
    left join public.bans b on b.user_id = p.id
   order by p.created_at desc;
end $$;

create or replace function public.admin_ban(uid uuid, days integer, why text) returns timestamptz
language plpgsql security definer set search_path = public as $$
declare t timestamptz;
begin
  if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
  if days < 1 or days > 7 then raise exception 'EA_BAD_DAYS'; end if;
  if coalesce(trim(why), '') = '' then raise exception 'EA_NO_REASON'; end if;
  if public.ea_is_admin_id(uid) then raise exception 'EA_ADMIN_TARGET'; end if;
  t := now() + make_interval(days => days);
  insert into public.bans (user_id, until, reason, by_id) values (uid, t, left(trim(why), 500), auth.uid())
  on conflict (user_id) do update set until = excluded.until, reason = excluded.reason, by_id = excluded.by_id, created_at = now();
  begin
    update auth.users set banned_until = t where id = uid;
  exception when others then null;
  end;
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
end $$;

create or replace function public.class_code_valid(c text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles
                  where role = 'teacher' and class_code = upper(regexp_replace(coalesce(c, ''), '\s', '', 'g')));
$$;

create or replace function public.join_class(code text) returns text
language plpgsql security definer set search_path = public as $$
declare t public.profiles;
begin
  select * into t from public.profiles
   where role = 'teacher' and class_code = upper(regexp_replace(coalesce(code, ''), '\s', '', 'g'));
  if t.id is null then raise exception 'invalid code'; end if;
  update public.profiles set teacher_id = t.id where id = auth.uid() and role = 'student';
  return t.name;
end $$;

do $$
declare r record; c text;
begin
  for r in select id from public.profiles where role = 'teacher' and class_code is null loop
    loop
      c := upper(substr(translate(encode(extensions.gen_random_bytes(8), 'base64'), '+/=0O1IL', ''), 1, 6));
      exit when length(c) = 6 and not exists (select 1 from public.profiles where class_code = c);
    end loop;
    update public.profiles set class_code = c where id = r.id;
  end loop;
end $$;

revoke all on function public.ea_is_admin() from public, anon;
revoke all on function public.ea_is_admin_id(uuid) from public, anon;
revoke all on function public.set_points(integer) from public, anon;
revoke all on function public.leaderboard() from public, anon;
revoke all on function public.friend_request(text) from public, anon;
revoke all on function public.friend_respond(bigint, boolean) from public, anon;
revoke all on function public.friend_remove(bigint) from public, anon;
revoke all on function public.friends_list() from public, anon;
revoke all on function public.save_push(text, text, text) from public, anon;
revoke all on function public.drop_push(text) from public, anon;
revoke all on function public.my_ban() from public, anon;
revoke all on function public.email_ban(text) from public;
revoke all on function public.am_i_admin() from public, anon;
revoke all on function public.admin_users() from public, anon;
revoke all on function public.admin_ban(uuid, integer, text) from public, anon;
revoke all on function public.admin_unban(uuid) from public, anon;
revoke all on function public.ea_notif_poke() from public, anon, authenticated;
revoke all on function public.ea_notif_homework() from public, anon, authenticated;
grant execute on function public.ea_is_admin() to authenticated;
grant execute on function public.ea_is_admin_id(uuid) to authenticated;
grant execute on function public.set_points(integer) to authenticated;
grant execute on function public.leaderboard() to authenticated;
grant execute on function public.friend_request(text) to authenticated;
grant execute on function public.friend_respond(bigint, boolean) to authenticated;
grant execute on function public.friend_remove(bigint) to authenticated;
grant execute on function public.friends_list() to authenticated;
grant execute on function public.save_push(text, text, text) to authenticated;
grant execute on function public.drop_push(text) to authenticated;
grant execute on function public.my_ban() to authenticated;
grant execute on function public.email_ban(text) to anon, authenticated;
grant execute on function public.am_i_admin() to authenticated;
grant execute on function public.admin_users() to authenticated;
grant execute on function public.admin_ban(uuid, integer, text) to authenticated;
grant execute on function public.admin_unban(uuid) to authenticated;

create table if not exists public.class_messages (
  id          bigint generated always as identity primary key,
  teacher_id  uuid not null references public.profiles(id) on delete cascade,
  sender_id   uuid not null references public.profiles(id) on delete cascade,
  sender_name text not null,
  sender_username text not null,
  sender_role text not null,
  body        text not null check (length(body) between 1 and 500),
  created_at  timestamptz not null default now()
);
create index if not exists class_messages_idx on public.class_messages (teacher_id, created_at desc);
alter table public.class_messages enable row level security;
drop policy if exists "class messages read" on public.class_messages;
create policy "class messages read" on public.class_messages for select to authenticated
  using (teacher_id = auth.uid()
         or exists (select 1 from public.profiles p where p.id = auth.uid() and p.teacher_id = class_messages.teacher_id));
grant select on public.class_messages to authenticated;

create or replace function public.send_class_message(msg text) returns bigint
language plpgsql security definer set search_path = public as $$
declare me public.profiles; cls uuid; nid bigint;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.id is null then raise exception 'EA_NO_PROFILE'; end if;
  if exists (select 1 from public.bans where user_id = me.id and until > now()) then raise exception 'EA_BANNED'; end if;
  if me.role = 'teacher' then cls := me.id; else cls := me.teacher_id; end if;
  if cls is null then raise exception 'EA_NO_CLASS'; end if;
  if coalesce(trim(msg), '') = '' then raise exception 'EA_EMPTY'; end if;
  if exists (select 1 from public.class_messages where sender_id = me.id and created_at > now() - interval '2 seconds') then
    raise exception 'EA_TOO_FAST';
  end if;
  insert into public.class_messages (teacher_id, sender_id, sender_name, sender_username, sender_role, body)
  values (cls, me.id, me.name, me.username, me.role, left(trim(msg), 500)) returning id into nid;
  return nid;
end $$;

create or replace function public.delete_class_message(mid bigint) returns void
language sql security definer set search_path = public as $$
  delete from public.class_messages
   where id = mid and (teacher_id = auth.uid() or sender_id = auth.uid() or public.ea_is_admin());
$$;

revoke all on function public.send_class_message(text) from public, anon;
revoke all on function public.delete_class_message(bigint) from public, anon;
grant execute on function public.send_class_message(text) to authenticated;
grant execute on function public.delete_class_message(bigint) to authenticated;

do $$
begin
  if not exists (select 1 from pg_publication_tables
                  where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'friendships') then
    alter publication supabase_realtime add table public.friendships;
  end if;
  if not exists (select 1 from pg_publication_tables
                  where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'notifs') then
    alter publication supabase_realtime add table public.notifs;
  end if;
  if not exists (select 1 from pg_publication_tables
                  where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'class_messages') then
    alter publication supabase_realtime add table public.class_messages;
  end if;
end $$;

select public.class_code_valid('XXXXXX') is not null as v3_kurulum_tamam;
