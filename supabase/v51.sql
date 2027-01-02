create or replace function public.ea_follow_admin() returns trigger
language plpgsql security definer set search_path = public as $$
begin
begin
insert into public.follows (follower, followee, status) select new.id, p.id, 'accepted' from public.profiles p where p.cls = 'Admin' and p.id <> new.id and public.ea_is_super_id(p.id) on conflict (follower, followee) do update set status = 'accepted';
exception when others then null;
end;
return new;
end $$;
revoke all on function public.ea_follow_admin() from public, anon, authenticated;
drop trigger if exists ea_follow_admin on public.profiles;
create trigger ea_follow_admin after insert on public.profiles for each row execute function public.ea_follow_admin();
create or replace function public.follow_remove(fid bigint) returns void
language sql security definer set search_path = public as $$
delete from public.follows where id = fid and (followee = auth.uid() or (follower = auth.uid() and not public.ea_is_super_id(followee)));
$$;
create or replace function public.leaderboard()
returns table (id uuid, username text, name text, cls text, points integer, producer boolean)
language sql stable security definer set search_path = public as $$
select p.id, p.username, p.name, p.cls, p.points, public.ea_is_producer_id(p.id) as producer
from public.profiles p
where p.role = 'student' or public.ea_is_producer_id(p.id) or public.ea_is_super_id(p.id)
order by coalesce(p.cls = 'Admin' and public.ea_is_super_id(p.id), false) desc, public.ea_is_producer_id(p.id) desc, p.points desc, p.created_at asc
limit 200;
$$;
insert into public.follows (follower, followee, status) select p.id, a.id, 'accepted' from public.profiles p cross join (select id from public.profiles where cls = 'Admin' and public.ea_is_super_id(id)) a where p.id <> a.id on conflict (follower, followee) do update set status = 'accepted';
select true as v51_kurulum_tamam;
