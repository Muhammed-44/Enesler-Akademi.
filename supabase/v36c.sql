create or replace function public.qv_hist() returns json
language sql stable security definer set search_path = public as $$
select json_build_object('host', (select coalesce(json_agg(json_build_object('id', r.id, 'title', r.title, 'at', r.created_at, 'quiz', r.quiz_id, 'n', (select count(*) from public.qv_players p where p.room = r.id and not p.kicked), 'nq', r.qi + 1, 'win', (select p.nick from public.qv_players p where p.room = r.id and not p.kicked order by p.score desc limit 1)) order by r.created_at desc), '[]'::json) from (select * from public.qv_rooms where host = auth.uid() and phase = 'done' order by created_at desc limit (case when public.ea_is_pro_id(auth.uid()) then 100 else 5 end)) r), 'play', (select coalesce(json_agg(json_build_object('title', w.title, 'at', w.created_at, 'score', w.score, 'r', w.rnk, 'n', w.n) order by w.created_at desc), '[]'::json) from (select r.title, r.created_at, p.score, p.rnk, (select count(*) from public.qv_players y where y.room = r.id and not y.kicked) as n from public.qv_players p join public.qv_rooms r on r.id = p.room where p.user_id = auth.uid() and r.phase = 'done' and not p.kicked order by r.created_at desc limit 50) w));
$$;
create or replace function public.qv_report(rid uuid) returns json
language plpgsql stable security definer set search_path = public as $$
declare g public.qv_rooms%rowtype;
begin
select * into g from public.qv_rooms where id = rid and host = auth.uid() and phase = 'done';
if g.id is null then raise exception 'QV_HOST'; end if;
if not public.ea_is_pro_id(auth.uid()) then raise exception 'QV_PRO'; end if;
return json_build_object('title', g.title, 'at', g.created_at, 'quiz', g.quiz_id, 'teams', g.cfg->'teams',
'q', (select coalesce(json_agg(json_build_object('i', q.i, 'q', q.q, 'ex', q.ex, 'a', q.a, 'c', q.c, 't', q.t) order by q.i), '[]'::json) from public.qv_questions q where q.room = rid and q.i <= g.qi),
'p', (select coalesce(json_agg(json_build_object('n', p.nick, 'a', p.av, 'tm', p.team, 's', p.score, 'r', p.rnk, 'f', p.from_q, 'ans', (select coalesce(json_agg(json_build_array(a.i, a.opt, a.ok, a.ms, a.pts) order by a.i), '[]'::json) from public.qv_resp a where a.player = p.id)) order by p.score desc, p.joined), '[]'::json) from public.qv_players p where p.room = rid and not p.kicked));
end $$;
create or replace function public.qv_hist_del(rid uuid) returns void
language sql security definer set search_path = public as $$
delete from public.qv_rooms where id = rid and host = auth.uid() and phase in ('done','cancelled');
$$;
create or replace function public.qv_top() returns json
language sql stable security definer set search_path = public as $$
select case when auth.uid() is null then '[]'::json else (select coalesce(json_agg(json_build_object('n', w.name, 's', w.s, 'g', w.g, 'me', w.user_id = auth.uid()) order by w.s desc), '[]'::json) from (select p.user_id, f.name, sum(p.score) as s, count(*) as g from public.qv_players p join public.qv_rooms r on r.id = p.room join public.profiles f on f.id = p.user_id where r.phase = 'done' and not p.kicked and p.score > 0 and r.created_at > now() - interval '30 days' group by p.user_id, f.name order by sum(p.score) desc limit 20) w) end;
$$;
create index if not exists qv_players_uid on public.qv_players (user_id) where user_id is not null;
revoke all on function public.qv_hist(), public.qv_report(uuid), public.qv_hist_del(uuid), public.qv_top() from public, anon, authenticated;
grant execute on function public.qv_hist(), public.qv_report(uuid), public.qv_hist_del(uuid), public.qv_top() to authenticated;
select 'v36c_kurulum_tamam' as durum;
