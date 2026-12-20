create table if not exists public.ea_streak (user_id uuid primary key references public.profiles(id) on delete cascade, n integer not null default 0, best integer not null default 0, last_day date);
alter table public.ea_streak enable row level security;
revoke all on public.ea_streak from anon, authenticated;
create table if not exists public.ea_daily (user_id uuid not null references public.profiles(id) on delete cascade, day date not null, primary key (user_id, day));
alter table public.ea_daily enable row level security;
revoke all on public.ea_daily from anon, authenticated;
create table if not exists public.ea_remind (user_id uuid not null references public.profiles(id) on delete cascade, day date not null, slot integer not null, primary key (user_id, day, slot));
alter table public.ea_remind enable row level security;
revoke all on public.ea_remind from anon, authenticated;
create or replace function public.streak_state() returns json
language sql stable security definer set search_path = public as $$
select json_build_object(
'n', case when s.last_day >= (now() at time zone 'Europe/Istanbul')::date - 1 then s.n else 0 end,
'best', coalesce(s.best, 0),
'done', coalesce(s.last_day = (now() at time zone 'Europe/Istanbul')::date, false),
'bonus_pts', 20 * (select count(*) from public.ea_daily d where d.user_id = x.u))
from (select auth.uid() as u) x left join public.ea_streak s on s.user_id = x.u;
$$;
create or replace function public.streak_press(p_prev integer default 0, p_best integer default 0) returns json
language plpgsql security definer set search_path = public as $$
declare t date := (now() at time zone 'Europe/Istanbul')::date; s public.ea_streak%rowtype; k integer := 0;
begin
if auth.uid() is null then raise exception 'EA_AUTH'; end if;
insert into public.ea_streak (user_id) values (auth.uid()) on conflict do nothing;
select * into s from public.ea_streak where user_id = auth.uid() for update;
if s.last_day is distinct from t then
s.n := case when s.last_day = t - 1 then s.n + 1 when s.last_day is null then least(greatest(coalesce(p_prev, 0), 0), 3650) + 1 else 1 end;
s.best := greatest(s.best, s.n, case when s.last_day is null then least(greatest(coalesce(p_best, 0), 0), 3650) else 0 end);
update public.ea_streak set n = s.n, best = s.best, last_day = t where user_id = auth.uid();
insert into public.ea_daily (user_id, day) values (auth.uid(), t) on conflict do nothing;
get diagnostics k = row_count;
end if;
return json_build_object('n', s.n, 'best', s.best, 'done', true, 'gained', k = 1, 'bonus_pts', 20 * (select count(*) from public.ea_daily d where d.user_id = auth.uid()));
end $$;
revoke all on function public.streak_state() from public, anon;
revoke all on function public.streak_press(integer, integer) from public, anon;
grant execute on function public.streak_state() to authenticated;
grant execute on function public.streak_press(integer, integer) to authenticated;
create extension if not exists pg_cron;
create extension if not exists pg_net with schema extensions;
select cron.schedule('ea-streak-remind', '0 9,17 * * *', $c$select net.http_post(url := 'https://obmaexhbhkcvcndxbmzt.supabase.co/functions/v1/push', headers := '{"Content-Type":"application/json","apikey":"sb_publishable_hJRczPfIonEXKeQbwNHj2w_4VdJmE4N"}'::jsonb, body := '{"action":"streak"}'::jsonb)$c$);
select 'v33_kurulum_tamam' as durum;
