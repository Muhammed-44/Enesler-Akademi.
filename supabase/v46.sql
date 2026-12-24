create or replace function public.qv_join(p_pin text, p_nick text, p_av integer, p_dev text, p_team integer default null) returns json
language plpgsql security definer set search_path = public as $$
declare g public.qv_rooms%rowtype; p public.qv_players%rowtype; u uuid := auth.uid(); nk text := left(trim(regexp_replace(coalesce(p_nick,''), '\s+', ' ', 'g')), 16);
tc integer; tm integer;
begin
if length(coalesce(p_dev,'')) not between 16 and 64 then raise exception 'QV_DEV'; end if;
select * into g from public.qv_rooms where pin = p_pin and phase not in ('done','cancelled') and touched > now() - interval '6 hours' for update;
if g.id is null then raise exception 'QV_PIN'; end if;
select * into p from public.qv_players where room = g.id and (dev = p_dev or (u is not null and user_id = u)) order by kicked desc limit 1;
if p.id is not null then
if p.kicked then raise exception 'QV_KICKED'; end if;
return json_build_object('token', p.token, 'room', g.id, 'back', true);
end if;
if g.host = u then raise exception 'QV_SELF'; end if;
if u is null and not coalesce((g.cfg->>'guest')::boolean, true) then raise exception 'QV_LOGIN'; end if;
if g.locked then raise exception 'QV_LOCKED'; end if;
if g.phase <> 'lobby' and not coalesce((g.cfg->>'late')::boolean, true) then raise exception 'QV_LATE'; end if;
if not coalesce((g.cfg->>'nick')::boolean, true) then
select left(name, 16) into nk from public.profiles where id = u;
if nk is null then select 'Oyuncu ' || (count(*) + 1) into nk from public.qv_players where room = g.id; end if;
if exists (select 1 from public.qv_players where room = g.id and lower(nick) = lower(nk)) then nk := left(nk, 12) || ' ' || (select count(*) + 1 from public.qv_players where room = g.id); end if;
end if;
if length(nk) < 2 then raise exception 'QV_NICK'; end if;
if (select count(*) from public.qv_players where room = g.id and not kicked) >= 75 then raise exception 'QV_FULL'; end if;
tc := jsonb_array_length(coalesce(nullif(g.cfg->'teams','null'::jsonb),'[]'::jsonb));
if tc > 0 then
if coalesce((g.cfg->>'tself')::boolean, false) and p_team between 0 and tc - 1 then tm := p_team; else
select k.i into tm from generate_series(0, tc - 1) k(i) left join public.qv_players y on y.room = g.id and y.team = k.i and not y.kicked group by k.i order by count(y.id), k.i limit 1;
end if;
end if;
begin
insert into public.qv_players (room, dev, user_id, nick, av, team, from_q) values (g.id, p_dev, u, nk, greatest(0, least(coalesce(p_av, 0), 83043)), tm, case when g.phase = 'question' then g.qi else g.qi + 1 end) returning * into p;
exception when unique_violation then raise exception 'QV_NICKUSED';
end;
perform public.qv_sig('qvh-' || g.id);
return json_build_object('token', p.token, 'room', g.id, 'back', false);
end $$;
create table if not exists public.qv_pow (room uuid not null references public.qv_rooms(id) on delete cascade, i integer not null, player uuid not null references public.qv_players(id) on delete cascade, k integer not null, tg uuid[] not null default '{}', d jsonb not null default '{}'::jsonb, til timestamptz, g integer not null default 0, primary key (player, i));
create index if not exists qv_pow_room on public.qv_pow (room, i);
alter table public.qv_pow enable row level security;
revoke all on public.qv_pow from anon, authenticated;
create or replace function public.qv_avatar(tk uuid, p_av integer) returns void
language plpgsql security definer set search_path = public as $$
declare p public.qv_players%rowtype;
begin
select * into p from public.qv_players where token = tk and not kicked;
if p.id is null then raise exception 'QV_TOKEN'; end if;
if not exists (select 1 from public.qv_rooms where id = p.room and phase = 'lobby') then return; end if;
update public.qv_players set av = greatest(0, least(coalesce(p_av, 0), 83043)) where id = p.id;
perform public.qv_sig('qvh-' || p.room);
end $$;
create or replace function public.qv_kr(a integer) returns integer
language sql immutable set search_path = public as $$
select case when a > 99 then ((a - 100) % 24) % 16 else a % 16 end;
$$;
create or replace function public.qv_rivals(tk uuid) returns json
language sql stable security definer set search_path = public as $$
select coalesce(json_agg(json_build_object('id', y.id, 'n', y.nick, 'a', y.av, 's', y.score, 'z', p.team is not null and y.team = p.team, 'kl', public.qv_kr(y.av) = 4) order by y.score desc, y.nick), '[]'::json) from public.qv_players p join public.qv_players y on y.room = p.room and y.id <> p.id and not y.kicked where p.token = tk and not p.kicked;
$$;
create or replace function public.qv_power(tk uuid, q integer, tg jsonb default null) returns json
language plpgsql security definer set search_path = public as $$
declare p public.qv_players%rowtype; g public.qv_rooms%rowtype; s public.qv_questions%rowtype; k integer; n integer; w uuid[] := '{}'; d jsonb := '{}'; e timestamptz; t timestamptz; cv boolean;
begin
select * into p from public.qv_players where token = tk and not kicked for update;
if p.id is null then raise exception 'QV_TOKEN'; end if;
select * into g from public.qv_rooms where id = p.room for update;
t := clock_timestamp();
k := public.qv_kr(p.av);
if k = 4 or not coalesce((g.cfg->>'pw')::boolean, true) or g.phase <> 'question' or g.qi <> q or g.paused_at is not null or t < g.q_start or t > g.q_end then return json_build_object('ok', false, 'e', 'zaman'); end if;
if exists (select 1 from public.qv_pow x where x.player = p.id and x.i = g.qi) then return json_build_object('ok', true); end if;
select count(*) into n from public.qv_pow x where x.player = p.id;
if n >= (case when k = 5 then 2 else 1 end) then return json_build_object('ok', false, 'e', 'bitti'); end if;
select exists (select 1 from public.qv_resp a where a.room = g.id and a.i = g.qi and a.player = p.id) into cv;
if cv and k not in (2, 6, 11, 15) then return json_build_object('ok', false, 'e', 'cevap'); end if;
select * into s from public.qv_questions x where x.room = g.id and x.i = g.qi;
if k in (0, 5, 10, 14) and (s.ex->>'kd' is not null or s.c not between 0 and 3) then return json_build_object('ok', false, 'e', 'tur'); end if;
if k in (0, 5) then select jsonb_build_object('x', jsonb_agg(z)) into d from (select z from generate_series(0, 3) z where z <> s.c order by random() limit (case when k = 0 then 2 else 1 end)) y;
elsif k = 14 then d := jsonb_build_object('c', s.c);
elsif k = 10 then select jsonb_build_object('d', jsonb_build_array(count(*) filter (where opt = 0), count(*) filter (where opt = 1), count(*) filter (where opt = 2), count(*) filter (where opt = 3))) into d from public.qv_resp a where a.room = g.id and a.i = g.qi;
elsif k in (2, 6, 7, 11) then
select coalesce(array_agg(id), '{}') into w from (select y.id from public.qv_players y where y.room = g.id and y.id <> p.id and not y.kicked and (k = 7 or (public.qv_kr(y.av) <> 4 and (p.team is null or y.team is distinct from p.team) and not exists (select 1 from public.qv_resp a where a.room = g.id and a.i = g.qi and a.player = y.id) and not exists (select 1 from public.qv_pow b where b.room = g.id and b.i = g.qi and b.til is not null and y.id = any(b.tg)))) and (tg is null or jsonb_array_length(tg) = 0 or tg ? y.id::text) order by random() limit (case when k = 7 then 1 else 3 end)) z;
if cardinality(w) = 0 then return json_build_object('ok', false, 'e', 'hedef'); end if;
if k <> 7 then e := t + interval '4 seconds'; end if;
elsif k = 15 then update public.qv_rooms set q_end = q_end + interval '10 seconds' where id = g.id;
elsif k = 1 then insert into public.qv_resp (room, i, player, opt, ms) values (g.id, g.qi, p.id, 255, (extract(epoch from t - g.q_start) * 1000)::integer) on conflict do nothing;
end if;
insert into public.qv_pow (room, i, player, k, tg, d, til) values (g.id, g.qi, p.id, k, w, d, e);
perform public.qv_sig('qvh-' || g.id);
if k in (2, 6, 11, 15) then perform public.qv_sig('qv-' || g.id); end if;
return json_build_object('ok', true);
end $$;
create or replace function public.qv_pwme(pid uuid) returns json
language sql stable security definer set search_path = public as $$
select json_build_object('k', public.qv_kr(p.av), 'on', coalesce((g.cfg->>'pw')::boolean, true), 'u', (select count(*) from public.qv_pow x where x.player = p.id),
'b', (select json_build_object('d', x.d, 'g', x.g, 'n', (select json_agg(y.nick) from public.qv_players y where y.id = any(x.tg))) from public.qv_pow x where x.player = p.id and x.i = g.qi),
'h', (select json_build_object('k', x.k, 'n', y.nick, 't', x.til) from public.qv_pow x join public.qv_players y on y.id = x.player where x.room = g.id and x.i = g.qi and x.til > clock_timestamp() and p.id = any(x.tg) limit 1),
'f', (select json_agg(json_build_object('k', x.k, 'n', y.nick, 'g', x.g)) from public.qv_pow x join public.qv_players y on y.id = x.player where x.room = g.id and x.i = g.qi and x.g > 0 and x.k in (7, 13) and p.id = any(x.tg) and g.phase in ('reveal','board')))
from public.qv_players p join public.qv_rooms g on g.id = p.room where p.id = pid;
$$;
create or replace function public.qv_pwhost(rid uuid, q integer) returns json
language sql stable security definer set search_path = public as $$
select json_agg(json_build_object('id', p.id, 'n', p.nick, 'a', p.av, 'k', x.k, 'g', x.g, 't', (select json_agg(y.nick) from public.qv_players y where y.id = any(x.tg)))) from public.qv_pow x join public.qv_players p on p.id = x.player where x.room = rid and x.i = q;
$$;
create or replace function public.qv_pwscore(rid uuid, q integer) returns void
language plpgsql security definer set search_path = public as $$
declare r record; l public.qv_players%rowtype; n integer; dg integer;
begin
select count(*) into dg from public.qv_resp a join public.qv_players p on p.id = a.player and not p.kicked where a.room = rid and a.i = q and a.ok and a.opt <> 255;
for r in select x.player, x.k, x.tg, a.ok, a.pts, p.team, p.score from public.qv_pow x join public.qv_resp a on a.room = x.room and a.i = x.i and a.player = x.player join public.qv_players p on p.id = x.player and not p.kicked where x.room = rid and x.i = q and x.k in (1, 3, 7, 8, 9, 12, 13) order by a.ms loop
n := 0;
if r.k = 1 then n := 500 - r.pts;
elsif r.k = 3 and not r.ok then n := 400;
elsif r.ok and r.k = 7 then n := 300; update public.qv_players set score = score + 300 where id = any(r.tg);
elsif r.ok and r.k = 8 then n := r.pts;
elsif r.ok and r.k = 9 then n := greatest(0, 1000 - r.pts);
elsif r.ok and r.k = 12 then n := least(500, 50 * greatest(0, dg - 1));
elsif r.ok and r.k = 13 then
select * into l from public.qv_players y where y.room = rid and y.id <> r.player and not y.kicked and public.qv_kr(y.av) <> 4 and (r.team is null or y.team is distinct from r.team) order by y.score desc, y.nick limit 1;
if l.id is not null then n := least(200, l.score); update public.qv_players set score = score - n where id = l.id; update public.qv_pow set tg = array[l.id] where player = r.player and i = q; end if;
end if;
update public.qv_pow set g = (case when r.k = 1 then 500 else n end) where player = r.player and i = q;
if n <> 0 then update public.qv_players set score = score + n where id = r.player; update public.qv_resp set pts = pts + n where room = rid and i = q and player = r.player; end if;
end loop;
end $$;
do $do$
declare d text; a text;
begin
d := pg_get_functiondef('public.qv_score(uuid)'::regprocedure);
if d not like '%qv_pwscore%' then
d := replace(d, 'else opt = s.c end)', 'when opt = 255 and exists (select 1 from public.qv_pow w where w.player = qv_resp.player and w.i = g.qi and w.k = 1) then true else opt = s.c end)');
d := replace(d, 'then streak + 1 else 0 end', 'then streak + 1 when exists (select 1 from public.qv_pow w where w.player = p.id and w.i = g.qi and w.k = 3) then streak else 0 end');
d := replace(d, 'insert into public.qv_seen', 'if s.pts then perform public.qv_pwscore(rid, g.qi); end if;' || chr(10) || 'insert into public.qv_seen');
execute d;
end if;
d := pg_get_functiondef('public.qv_me(uuid)'::regprocedure);
if d not like '%qv_pwme%' then execute replace(d, '''stat'', e)', '''pw'', public.qv_pwme(p.id), ''stat'', e)'); end if;
d := pg_get_functiondef('public.qv_host(uuid, integer)'::regprocedure);
if d not like '%qv_pwhost%' then
d := replace(d, '''res'', res,', '''res'', res, ''pw'', public.qv_pwhost(rid, g.qi),');
d := replace(d, 'b.i = g.qi and b.ok and', 'b.i = g.qi and b.ok and b.opt <> 255 and');
d := replace(d, '(where a.ok)', '(where a.ok and a.opt <> 255)');
d := replace(d, '(where ok) as mn', '(where ok and opt <> 255) as mn');
execute d;
end if;
end $do$;
create or replace function public.qv_ver() returns integer
language sql immutable set search_path = public as $$
select 46;
$$;
revoke all on function public.qv_kr(integer), public.qv_rivals(uuid), public.qv_power(uuid, integer, jsonb), public.qv_pwme(uuid), public.qv_pwhost(uuid, integer), public.qv_pwscore(uuid, integer), public.qv_join(text, text, integer, text, integer), public.qv_avatar(uuid, integer), public.qv_ver() from public, anon, authenticated;
grant execute on function public.qv_rivals(uuid), public.qv_power(uuid, integer, jsonb), public.qv_join(text, text, integer, text, integer), public.qv_avatar(uuid, integer), public.qv_ver() to anon, authenticated;
select case when (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and ((proname = 'qv_join' and prosrc like '%83043%') or (proname = 'qv_score' and prosrc like '%qv_pwscore%' and prosrc like '%opt = 255%' and prosrc like '%w.k = 3%') or (proname = 'qv_me' and prosrc like '%qv_pwme%') or (proname = 'qv_host' and prosrc like '%qv_pwhost%') or proname = 'qv_power')) = 5 then 'v46_kurulum_tamam' else 'v46_eksik' end as sonuc;
