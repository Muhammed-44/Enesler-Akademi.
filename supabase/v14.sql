create table if not exists public.feedback (id bigint generated always as identity primary key, user_id uuid references public.profiles(id) on delete set null, username text, name text, kind text not null check (kind in ('good', 'bad', 'idea', 'bug')), rating int check (rating between 1 and 5), body text not null check (length(body) between 3 and 1000), device text, is_read boolean not null default false, created_at timestamptz not null default now());
create index if not exists feedback_created_idx on public.feedback (created_at desc);
alter table public.feedback enable row level security;
revoke all on public.feedback from anon, authenticated;
create or replace function public.send_feedback(kind text, body text, rating int default null, device text default null) returns bigint language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare me public.profiles; nid bigint;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.id is null then raise exception 'EA_NO_PROFILE'; end if;
  if kind is null or kind not in ('good', 'bad', 'idea', 'bug') then raise exception 'EA_BAD_KIND'; end if;
  body := left(coalesce(trim(body), ''), 1000);
  if length(body) < 3 then raise exception 'EA_EMPTY'; end if;
  if rating is not null and (rating < 1 or rating > 5) then rating := null; end if;
  if exists (select 1 from public.feedback f where f.user_id = me.id and f.created_at > now() - interval '30 seconds') then raise exception 'EA_TOO_FAST'; end if;
  if (select count(*) from public.feedback f where f.user_id = me.id and f.created_at > now() - interval '1 day') >= 10 then raise exception 'EA_LIMIT'; end if;
  insert into public.feedback (user_id, username, name, kind, rating, body, device) values (me.id, me.username, me.name, kind, rating, body, left(device, 120)) returning id into nid;
  return nid;
end $$;
create or replace function public.admin_feedback_list() returns table (id bigint, user_id uuid, username text, name text, kind text, rating int, body text, device text, is_read boolean, created_at timestamptz) language plpgsql stable security definer set search_path = public as $$
begin
  if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
  return query select f.id, f.user_id, f.username, f.name, f.kind, f.rating, f.body, f.device, f.is_read, f.created_at from public.feedback f order by f.created_at desc limit 500;
end $$;
create or replace function public.admin_feedback_mark(fid bigint, val boolean) returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
  if fid is null then update public.feedback set is_read = coalesce(val, true) where is_read <> coalesce(val, true); else update public.feedback set is_read = coalesce(val, true) where id = fid; end if;
end $$;
create or replace function public.admin_feedback_delete(fid bigint) returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
  delete from public.feedback where id = fid;
end $$;
revoke all on function public.send_feedback(text, text, int, text) from public, anon;
revoke all on function public.admin_feedback_list() from public, anon;
revoke all on function public.admin_feedback_mark(bigint, boolean) from public, anon;
revoke all on function public.admin_feedback_delete(bigint) from public, anon;
grant execute on function public.send_feedback(text, text, int, text) to authenticated;
grant execute on function public.admin_feedback_list() to authenticated;
grant execute on function public.admin_feedback_mark(bigint, boolean) to authenticated;
grant execute on function public.admin_feedback_delete(bigint) to authenticated;
select true as v14_kurulum_tamam;
