create or replace function public.qv_open(qid uuid) returns uuid
language plpgsql security definer set search_path = public as $$
declare u uuid := auth.uid(); z public.qv_quizzes%rowtype; r uuid; p text; e jsonb; n integer := 0; k integer; ord integer[];
begin
if u is null then raise exception 'QV_AUTH'; end if;
select * into z from public.qv_quizzes where id = qid and (owner = u or vis = 'all');
if z.id is null then raise exception 'QV_NOTFOUND'; end if;
if jsonb_array_length(coalesce(nullif(z.cfg->'teams','null'::jsonb),'[]'::jsonb)) > 0 and not public.ea_is_pro_id(u) then raise exception 'QV_PRO'; end if;
delete from public.qv_rooms where phase = 'cancelled' and touched < now() - interval '1 day';
update public.qv_questions q set img = null, aud = null from public.qv_rooms o where o.id = q.room and o.phase = 'done' and o.host = u and (q.img is not null or q.aud is not null);
update public.qv_rooms set phase = 'cancelled' where phase not in ('done','cancelled') and (host = u or touched < now() - interval '6 hours');
for k in 1..40 loop
p := (100000 + (('x' || substr(md5(gen_random_uuid()::text), 1, 8))::bit(32)::bigint % 900000))::text;
begin
insert into public.qv_rooms (pin, host, quiz_id, title, cfg, nq) values (p, u, z.id, z.title, z.cfg, jsonb_array_length(z.qs)) returning id into r;
exit;
exception when unique_violation then r := null;
end;
end loop;
if r is null then raise exception 'QV_PIN'; end if;
for e in select v from jsonb_array_elements(z.qs) with ordinality w(v, o) order by case when coalesce((z.cfg->>'mixq')::boolean, false) then random() else o end loop
if coalesce((z.cfg->>'mixa')::boolean, true) then select array_agg(s order by random()) into ord from generate_series(0, 3) s; else ord := array[0,1,2,3]; end if;
insert into public.qv_questions (room, i, q, a, c, x, t, pts, img, aud, ex, src) values (r, n, e->>'q', jsonb_build_array(e->'a'->ord[1], e->'a'->ord[2], e->'a'->ord[3], e->'a'->ord[4]), array_position(ord, (e->>'c')::integer) - 1, coalesce(e->>'x',''), coalesce((e->>'t')::integer, (z.cfg->>'t')::integer, 20), coalesce((e->>'pts')::boolean, true), e->>'img', e->>'aud', jsonb_strip_nulls(jsonb_build_object('ar', e->'ar', 'ctx', e->'ctx', 'say', e->'say', 'ty', e->'ty')), e->>'id');
n := n + 1;
end loop;
update public.qv_quizzes set plays = plays + 1 where id = z.id;
insert into public.qv_seen (user_id, src) select u, src from public.qv_questions where room = r and src is not null and length(src) <= 24 on conflict do nothing;
return r;
end $$;
create or replace function public.qv_active() returns uuid
language sql stable security definer set search_path = public as $$
select id from public.qv_rooms where host = auth.uid() and phase not in ('done','cancelled') and touched > now() - interval '6 hours' order by created_at desc limit 1;
$$;
create or replace function public.qv_score(rid uuid) returns void
language plpgsql security definer set search_path = public as $$
declare g public.qv_rooms%rowtype; s public.qv_questions%rowtype;
begin
select * into g from public.qv_rooms where id = rid;
select * into s from public.qv_questions where room = rid and i = g.qi;
update public.qv_resp set ok = (opt = s.c) where room = rid and i = g.qi;
update public.qv_players p set streak = case when exists (select 1 from public.qv_resp a where a.room = rid and a.i = g.qi and a.player = p.id and a.ok) then streak + 1 else 0 end where p.room = rid;
update public.qv_resp a set pts = case when not a.ok or not s.pts then 0 else (case when not coalesce((g.cfg->>'speed')::boolean, true) or a.ms <= s.t * 100 then 1000 when a.ms <= s.t * 250 then 900 when a.ms <= s.t * 500 then 800 when a.ms <= s.t * 750 then 650 when a.ms <= s.t * 900 then 550 else 500 end) + (case when coalesce((g.cfg->>'streak')::boolean, false) then 100 * least(p.streak - 1, 5) else 0 end) end from public.qv_players p where p.id = a.player and a.room = rid and a.i = g.qi;
update public.qv_players p set score = p.score + a.pts from public.qv_resp a where a.room = rid and a.i = g.qi and a.player = p.id;
insert into public.qv_seen (user_id, src) select p.user_id, s.src from public.qv_players p where p.room = rid and p.user_id is not null and s.src is not null and length(s.src) <= 24 on conflict do nothing;
update public.qv_players p set prev_rnk = p.rnk, rnk = w.r from (select id, rank() over (order by score desc) as r from public.qv_players where room = rid and not kicked) w where w.id = p.id;
end $$;
create or replace function public.qv_ctl(rid uuid, act text, ph text default null, q integer default null, pid uuid default null) returns boolean
language plpgsql security definer set search_path = public as $$
declare g public.qv_rooms%rowtype; n integer; tt integer;
begin
select * into g from public.qv_rooms where id = rid and host = auth.uid() for update;
if g.id is null then raise exception 'QV_HOST'; end if;
if g.phase in ('done','cancelled') or (ph is not null and ph <> g.phase) or (q is not null and act not in ('team','theme') and q <> g.qi) then return false; end if;
if act in ('lock','unlock') then update public.qv_rooms set locked = (act = 'lock') where id = rid;
elsif act = 'theme' then update public.qv_rooms set cfg = jsonb_set(cfg, '{th}', to_jsonb(greatest(0, least(coalesce(q, 0), 20)))) where id = rid;
elsif act = 'team' then update public.qv_players set team = q where id = pid and room = rid and g.phase = 'lobby' and q between 0 and jsonb_array_length(coalesce(nullif(g.cfg->'teams','null'::jsonb),'[]'::jsonb)) - 1;
elsif act = 'kick' then update public.qv_players set kicked = true, rnk = null where id = pid and room = rid;
elsif act = 'cancel' then update public.qv_rooms set phase = 'cancelled' where id = rid;
elsif act = 'end' then
if g.phase = 'lobby' then return false; end if;
if g.phase = 'question' then perform public.qv_score(rid); end if;
update public.qv_rooms set phase = 'done', paused_at = null where id = rid;
elsif act = 'pause' and g.phase = 'question' and g.paused_at is null and clock_timestamp() < g.q_end then update public.qv_rooms set paused_at = clock_timestamp() where id = rid;
elsif act = 'resume' and g.paused_at is not null then update public.qv_rooms set q_start = q_start + (clock_timestamp() - paused_at), q_end = q_end + (clock_timestamp() - paused_at), paused_at = null where id = rid;
elsif act = 'reveal' and g.phase = 'question' then
perform public.qv_score(rid);
update public.qv_rooms set phase = 'reveal', paused_at = null, q_end = least(q_end, clock_timestamp()) where id = rid;
elsif act = 'board' and g.phase = 'reveal' then update public.qv_rooms set phase = 'board' where id = rid;
elsif act in ('start','next') then
if act = 'start' then
if g.phase <> 'lobby' then return false; end if;
select count(*) into n from public.qv_players where room = rid and not kicked;
if n < 4 then raise exception 'QV_MIN'; end if;
elsif g.phase not in ('reveal','board') then return false; end if;
if g.qi + 1 >= g.nq then update public.qv_rooms set phase = 'done' where id = rid;
else
select t into tt from public.qv_questions where room = rid and i = g.qi + 1;
update public.qv_rooms set phase = 'question', qi = g.qi + 1, paused_at = null, q_start = clock_timestamp() + interval '5 seconds', q_end = clock_timestamp() + interval '5 seconds' + make_interval(secs => tt) where id = rid;
end if;
else return false; end if;
update public.qv_rooms set touched = now() where id = rid;
perform public.qv_sig('qv-' || rid);
return true;
end $$;
create or replace function public.qv_host(rid uuid, kq integer default -1) returns json
language plpgsql stable security definer set search_path = public as $$
declare g public.qv_rooms%rowtype; s public.qv_questions%rowtype; sh boolean; o json; ps json; res json;
begin
select * into g from public.qv_rooms where id = rid and host = auth.uid();
if g.id is null then raise exception 'QV_HOST'; end if;
sh := g.phase in ('reveal','board','done');
select * into s from public.qv_questions where room = rid and i = g.qi;
select coalesce(json_agg(json_build_object('id', p.id, 'n', p.nick, 'a', p.av, 'tm', p.team, 's', p.score, 'r', p.rnk, 'pr', p.prev_rnk, 'on', p.seen > now() - interval '25 seconds', 'k', p.streak, 'ans', exists (select 1 from public.qv_resp a where a.room = rid and a.i = g.qi and a.player = p.id)) order by p.score desc, p.joined), '[]'::json) into ps from public.qv_players p where p.room = rid and not p.kicked;
if s.room is not null then
o := json_build_object('q', s.q, 'a', s.a, 't', s.t, 'img', case when kq is distinct from g.qi then s.img end, 'aud', case when kq is distinct from g.qi then s.aud end, 'ex', s.ex, 'c', case when sh then s.c end, 'x', case when sh then s.x end);
if sh then
select json_build_object('d', json_build_array(count(*) filter (where opt = 0), count(*) filter (where opt = 1), count(*) filter (where opt = 2), count(*) filter (where opt = 3)), 'ok', count(*) filter (where a.ok), 'bad', count(*) filter (where not a.ok), 'fast', (select json_build_object('n', p2.nick, 'a', p2.av, 'ms', b.ms) from public.qv_resp b join public.qv_players p2 on p2.id = b.player where b.room = rid and b.i = g.qi and b.ok and not p2.kicked order by b.ms limit 1)) into res from public.qv_resp a join public.qv_players p on p.id = a.player and not p.kicked where a.room = rid and a.i = g.qi;
end if;
end if;
return json_build_object('id', g.id, 'pin', g.pin, 'title', g.title, 'cfg', g.cfg, 'ph', g.phase, 'qi', g.qi, 'nq', g.nq, 'lock', g.locked, 'now', clock_timestamp(), 'st', g.q_start, 'en', g.q_end, 'pa', g.paused_at, 'p', ps, 'tm', (select json_agg(json_build_object('i', w.team, 'n', w.n, 's', w.s) order by w.s desc) from (select team, count(*) as n, round(avg(score)) as s from public.qv_players where room = rid and not kicked and team is not null group by team) w), 'q', o, 'res', res,
'stat', case when g.phase = 'done' then (select json_agg(json_build_object('id', p.id, 'ok', x.ok, 'bad', x.bad, 'blank', greatest(g.qi + 1 - p.from_q - x.ok - x.bad, 0), 'avg', x.av, 'min', x.mn)) from public.qv_players p cross join lateral (select count(*) filter (where ok) as ok, count(*) filter (where not ok) as bad, round(avg(ms)) as av, min(ms) filter (where ok) as mn from public.qv_resp where player = p.id) x where p.room = rid and not p.kicked) end);
end $$;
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
insert into public.qv_players (room, dev, user_id, nick, av, team, from_q) values (g.id, p_dev, u, nk, greatest(0, least(coalesce(p_av, 0), 47)), tm, case when g.phase = 'question' then g.qi else g.qi + 1 end) returning * into p;
exception when unique_violation then raise exception 'QV_NICKUSED';
end;
perform public.qv_sig('qvh-' || g.id);
return json_build_object('token', p.token, 'room', g.id, 'back', false);
end $$;
create or replace function public.qv_me(tk uuid) returns json
language plpgsql security definer set search_path = public as $$
declare p public.qv_players%rowtype; g public.qv_rooms%rowtype; a public.qv_resp%rowtype; sh boolean; e json;
begin
select * into p from public.qv_players where token = tk;
if p.id is null then raise exception 'QV_TOKEN'; end if;
select * into g from public.qv_rooms where id = p.room;
if p.seen < now() - interval '8 seconds' then update public.qv_players set seen = now() where id = p.id; end if;
select * into a from public.qv_resp where room = g.id and i = g.qi and player = p.id;
sh := g.phase in ('reveal','board','done');
if g.phase = 'done' then select json_build_object('ok', count(*) filter (where ok), 'bad', count(*) filter (where not ok), 'blank', greatest(g.qi + 1 - p.from_q - count(*), 0), 'avg', round(avg(ms)), 'min', min(ms) filter (where ok)) into e from public.qv_resp where player = p.id; end if;
return json_build_object('ph', case when p.kicked then 'kicked' else g.phase end, 'title', g.title, 'th', g.cfg->'th', 'nick', p.nick, 'av', p.av, 'tm', case when p.team is not null then g.cfg->'teams'->p.team end, 'qi', g.qi, 'nq', g.nq, 'now', clock_timestamp(), 'st', g.q_start, 'en', g.q_end, 'pa', g.paused_at, 'opt', a.opt, 'ok', case when sh then a.ok end, 'pts', case when sh then a.pts end, 'score', p.score, 'r', p.rnk, 'pr', p.prev_rnk, 'k', p.streak, 'n', (select count(*) from public.qv_players where room = g.id and not kicked), 'stat', e);
end $$;
create or replace function public.qv_answer(tk uuid, q integer, o integer) returns json
language plpgsql security definer set search_path = public as $$
declare p public.qv_players%rowtype; g public.qv_rooms%rowtype; t timestamptz; z integer;
begin
select * into p from public.qv_players where token = tk and not kicked;
if p.id is null then raise exception 'QV_TOKEN'; end if;
select * into g from public.qv_rooms where id = p.room for share;
t := clock_timestamp();
if o is null or o not between 0 and 3 or g.phase <> 'question' or g.qi <> q or g.paused_at is not null or t < g.q_start or t > g.q_end then return json_build_object('ok', false); end if;
insert into public.qv_resp (room, i, player, opt, ms) values (g.id, g.qi, p.id, o, (extract(epoch from t - g.q_start) * 1000)::integer) on conflict do nothing;
select opt into z from public.qv_resp where room = g.id and i = g.qi and player = p.id;
perform public.qv_sig('qvh-' || g.id);
return json_build_object('ok', true, 'opt', z);
end $$;
create or replace function public.qv_info(p_pin text) returns json
language sql stable security definer set search_path = public as $$
select json_build_object('title', title, 'nick', coalesce((cfg->>'nick')::boolean, true), 'guest', coalesce((cfg->>'guest')::boolean, true), 'teams', case when coalesce((cfg->>'tself')::boolean, false) then nullif(cfg->'teams','null'::jsonb) end) from public.qv_rooms where pin = p_pin and phase not in ('done','cancelled') and touched > now() - interval '6 hours';
$$;
revoke all on function public.qv_info(text) from public, anon, authenticated;
grant execute on function public.qv_info(text) to anon, authenticated;
revoke all on function public.qv_open(uuid), public.qv_active(), public.qv_score(uuid), public.qv_ctl(uuid, text, text, integer, uuid), public.qv_host(uuid, integer), public.qv_join(text, text, integer, text, integer), public.qv_me(uuid), public.qv_answer(uuid, integer, integer) from public, anon, authenticated;
grant execute on function public.qv_open(uuid), public.qv_active(), public.qv_ctl(uuid, text, text, integer, uuid), public.qv_host(uuid, integer) to authenticated;
grant execute on function public.qv_join(text, text, integer, text, integer), public.qv_me(uuid), public.qv_answer(uuid, integer, integer) to anon, authenticated;
select 'v36b_kurulum_tamam' as durum;
