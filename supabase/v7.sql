create table if not exists public.follows ( id bigint generated always as identity primary key, follower uuid not null references public.profiles(id) on delete cascade, followee uuid not null references public.profiles(id) on delete cascade, status text not null default 'pending' check (status in ('pending','accepted')), created_at timestamptz not null default now(), unique (follower, followee), check (follower <> followee) );
create index if not exists follows_followee_idx on public.follows (followee, status);
alter table public.follows enable row level security;
drop policy if exists "follows own" on public.follows;
create policy "follows own" on public.follows for select to authenticated using (follower = auth.uid() or followee = auth.uid());
revoke all on public.follows from anon, authenticated;
grant select on public.follows to authenticated;

insert into public.follows (follower, followee, status) select f.a, f.b, 'accepted' from public.friendships f where f.status = 'accepted' on conflict (follower, followee) do nothing;
insert into public.follows (follower, followee, status) select f.b, f.a, 'accepted' from public.friendships f where f.status = 'accepted' on conflict (follower, followee) do nothing;

create or replace function public.follow_request(target text) returns text
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare me public.profiles; t public.profiles; st text;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.id is null then raise exception 'EA_NOT_LOGGED_IN'; end if;
  select * into t from public.profiles where username = lower(trim(both '@ ' from target));
  if t.id is null then raise exception 'EA_NO_USER'; end if;
  if t.id = me.id then raise exception 'EA_SELF'; end if;
  select status into st from public.follows where follower = me.id and followee = t.id;
  if st is not null then return st; end if;
  if (select count(*) from public.follows where follower = me.id and created_at > now() - interval '1 hour') >= 60 then raise exception 'EA_LIMIT'; end if;
  insert into public.follows (follower, followee, status) values (me.id, t.id, 'pending');
  insert into public.notifs (to_id, from_id, kind, from_username, from_name) values (t.id, me.id, 'follow_req', me.username, me.name);
  return 'pending';
end $$;

create or replace function public.follow_respond(fid bigint, accept boolean) returns void
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare f public.follows; me public.profiles;
begin
  select * into f from public.follows where id = fid and followee = auth.uid();
  if f.id is null then raise exception 'EA_NOT_FOUND'; end if;
  if accept then
    update public.follows set status = 'accepted' where id = fid;
    select * into me from public.profiles where id = auth.uid();
    insert into public.notifs (to_id, from_id, kind, from_username, from_name) values (f.follower, me.id, 'follow_ok', me.username, me.name);
  else
    delete from public.follows where id = fid;
  end if;
end $$;

create or replace function public.follow_remove(fid bigint) returns void
language sql security definer set search_path = public as $$
  delete from public.follows where id = fid and (follower = auth.uid() or followee = auth.uid());
$$;

create or replace function public.follow_lists() returns table (id bigint, kind text, user_id uuid, username text, name text, cls text, points integer, producer boolean, mutual boolean, created_at timestamptz)
language sql stable security definer set search_path = public as $$
  select f.id, case when f.followee = auth.uid() then (case when f.status = 'accepted' then 'follower' else 'incoming' end) else (case when f.status = 'accepted' then 'following' else 'outgoing' end) end, p.id, p.username, p.name, p.cls, p.points, public.ea_is_admin_id(p.id), exists (select 1 from public.follows g where g.follower = p.id and g.followee = auth.uid() and g.status = 'accepted') and exists (select 1 from public.follows h where h.follower = auth.uid() and h.followee = p.id and h.status = 'accepted'), f.created_at from public.follows f join public.profiles p on p.id = case when f.follower = auth.uid() then f.followee else f.follower end where f.follower = auth.uid() or f.followee = auth.uid() order by p.name;
$$;

create table if not exists public.game_rooms ( id uuid primary key default gen_random_uuid(), host uuid not null references public.profiles(id) on delete cascade, guest uuid not null references public.profiles(id) on delete cascade, game text not null default 'duel' check (game in ('duel')), seed integer not null, status text not null default 'invited' check (status in ('invited','accepted','declined','done')), host_score integer, guest_score integer, created_at timestamptz not null default now() );
alter table public.game_rooms enable row level security;
drop policy if exists "game rooms own" on public.game_rooms;
create policy "game rooms own" on public.game_rooms for select to authenticated using (host = auth.uid() or guest = auth.uid());
revoke all on public.game_rooms from anon, authenticated;
grant select on public.game_rooms to authenticated;

create or replace function public.game_invite(target text, game text default 'duel') returns uuid
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare me public.profiles; t public.profiles; rid uuid;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.id is null then raise exception 'EA_NOT_LOGGED_IN'; end if;
  select * into t from public.profiles where username = lower(trim(both '@ ' from target));
  if t.id is null then raise exception 'EA_NO_USER'; end if;
  if t.id = me.id then raise exception 'EA_SELF'; end if;
  if not exists (select 1 from public.follows where status = 'accepted' and ((follower = me.id and followee = t.id) or (follower = t.id and followee = me.id))) then raise exception 'EA_NOT_FRIENDS'; end if;
  if exists (select 1 from public.game_rooms where host = me.id and created_at > now() - interval '15 seconds') then raise exception 'EA_TOO_SOON'; end if;
  update public.game_rooms set status = 'declined' where host = me.id and status = 'invited';
  insert into public.game_rooms (host, guest, game, seed) values (me.id, t.id, 'duel', floor(random() * 2000000000)::int) returning id into rid;
  insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (t.id, me.id, 'game_inv', me.username, me.name, rid::text);
  return rid;
end $$;

create or replace function public.game_respond(rid uuid, accept boolean) returns void
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
begin
  update public.game_rooms set status = case when accept then 'accepted' else 'declined' end where id = rid and guest = auth.uid() and status = 'invited' and created_at > now() - interval '30 minutes';
  if not found then raise exception 'EA_NOT_FOUND'; end if;
end $$;

create or replace function public.game_finish(rid uuid, score integer) returns void
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
begin
  update public.game_rooms set host_score = case when host = auth.uid() then greatest(0, least(score, 100000)) else host_score end, guest_score = case when guest = auth.uid() then greatest(0, least(score, 100000)) else guest_score end where id = rid and status = 'accepted' and (host = auth.uid() or guest = auth.uid());
  update public.game_rooms set status = 'done' where id = rid and host_score is not null and guest_score is not null;
end $$;

create or replace function public.game_cancel(rid uuid) returns void
language sql security definer set search_path = public as $$
  update public.game_rooms set status = 'declined' where id = rid and host = auth.uid() and status = 'invited';
$$;

revoke all on function public.follow_request(text) from public, anon;
revoke all on function public.follow_respond(bigint, boolean) from public, anon;
revoke all on function public.follow_remove(bigint) from public, anon;
revoke all on function public.follow_lists() from public, anon;
revoke all on function public.game_invite(text, text) from public, anon;
revoke all on function public.game_respond(uuid, boolean) from public, anon;
revoke all on function public.game_finish(uuid, integer) from public, anon;
revoke all on function public.game_cancel(uuid) from public, anon;
grant execute on function public.follow_request(text) to authenticated;
grant execute on function public.follow_respond(bigint, boolean) to authenticated;
grant execute on function public.follow_remove(bigint) to authenticated;
grant execute on function public.follow_lists() to authenticated;
grant execute on function public.game_invite(text, text) to authenticated;
grant execute on function public.game_respond(uuid, boolean) to authenticated;
grant execute on function public.game_finish(uuid, integer) to authenticated;
grant execute on function public.game_cancel(uuid) to authenticated;

do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'follows') then
    alter publication supabase_realtime add table public.follows;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'game_rooms') then
    alter publication supabase_realtime add table public.game_rooms;
  end if;
end $$;

select count(*) >= 0 as v7_kurulum_tamam from public.follows;
