create table if not exists public.qv_quizzes (id uuid primary key default gen_random_uuid(), owner uuid not null references public.profiles(id) on delete cascade, title text not null check (length(title) between 2 and 80), descr text not null default '' check (length(descr) <= 300), cat text not null check (cat in ('arapca','ilim','genel','bilim')), lvl text, vis text not null default 'me' check (vis in ('me','all')), cover text, cfg jsonb not null default '{}'::jsonb, qs jsonb not null, plays integer not null default 0, created_at timestamptz not null default now(), updated_at timestamptz not null default now());
create index if not exists qv_quizzes_owner on public.qv_quizzes (owner, updated_at desc);
create table if not exists public.qv_rooms (id uuid primary key default gen_random_uuid(), pin text not null, host uuid not null references public.profiles(id) on delete cascade, quiz_id uuid references public.qv_quizzes(id) on delete set null, title text not null, cfg jsonb not null, nq integer not null, phase text not null default 'lobby' check (phase in ('lobby','question','reveal','board','done','cancelled')), qi integer not null default -1, q_start timestamptz, q_end timestamptz, paused_at timestamptz, locked boolean not null default false, created_at timestamptz not null default now(), touched timestamptz not null default now());
create unique index if not exists qv_rooms_pin on public.qv_rooms (pin) where phase not in ('done','cancelled');
create index if not exists qv_rooms_host on public.qv_rooms (host, created_at desc);
create table if not exists public.qv_questions (room uuid not null references public.qv_rooms(id) on delete cascade, i integer not null, q text not null, a jsonb not null, c integer not null, x text not null default '', t integer not null, pts boolean not null default true, img text, aud text, ex jsonb not null default '{}'::jsonb, src text, primary key (room, i));
create table if not exists public.qv_players (id uuid primary key default gen_random_uuid(), token uuid not null unique default gen_random_uuid(), room uuid not null references public.qv_rooms(id) on delete cascade, dev text not null, user_id uuid references public.profiles(id) on delete set null, nick text not null, av integer not null default 0, team integer, score integer not null default 0, streak integer not null default 0, rnk integer, prev_rnk integer, from_q integer not null default 0, kicked boolean not null default false, joined timestamptz not null default now(), seen timestamptz not null default now());
create unique index if not exists qv_players_dev on public.qv_players (room, dev);
create unique index if not exists qv_players_user on public.qv_players (room, user_id) where user_id is not null;
create unique index if not exists qv_players_nick on public.qv_players (room, lower(nick)) where not kicked;
create table if not exists public.qv_resp (room uuid not null, i integer not null, player uuid not null references public.qv_players(id) on delete cascade, opt integer not null check (opt between 0 and 3), ms integer not null, ok boolean, pts integer, primary key (room, i, player), foreign key (room, i) references public.qv_questions(room, i) on delete cascade);
create table if not exists public.qv_seen (user_id uuid not null references public.profiles(id) on delete cascade, src text not null, at timestamptz not null default now(), primary key (user_id, src));
alter table public.qv_seen enable row level security;
revoke all on public.qv_seen from anon, authenticated;
alter table public.qv_quizzes enable row level security;
alter table public.qv_rooms enable row level security;
alter table public.qv_questions enable row level security;
alter table public.qv_players enable row level security;
alter table public.qv_resp enable row level security;
revoke all on public.qv_quizzes, public.qv_rooms, public.qv_questions, public.qv_players, public.qv_resp from anon, authenticated;
create or replace function public.qv_ping() returns integer language sql stable as $$ select 1 $$;
create or replace function public.qv_sig(topic text) returns void
language plpgsql security definer set search_path = public as $$
begin
perform realtime.send('{}'::jsonb, 's', topic, false);
exception when others then null;
end $$;
create or replace function public.qv_save(qid uuid, d jsonb) returns uuid
language plpgsql security definer set search_path = public as $$
declare u uuid := auth.uid(); e jsonb; r uuid; k integer; pro boolean; v text;
begin
if u is null then raise exception 'QV_AUTH'; end if;
if exists (select 1 from public.bans where user_id = u and until > now()) then raise exception 'QV_BAN'; end if;
pro := public.ea_is_pro_id(u);
v := case when d->>'vis' = 'all' then 'all' else 'me' end;
if v = 'all' and not exists (select 1 from public.profiles where id = u and role = 'teacher') then raise exception 'QV_TEACHER'; end if;
if jsonb_array_length(coalesce(nullif(d->'cfg'->'teams','null'::jsonb),'[]'::jsonb)) > 0 and not pro then raise exception 'QV_PRO'; end if;
if jsonb_array_length(coalesce(nullif(d->'cfg'->'teams','null'::jsonb),'[]'::jsonb)) not in (0,2,3,4,5,6) then raise exception 'QV_TEAMS'; end if;
if coalesce(d->>'cover','') !~ '^(data:image/(jpeg|png|webp);base64,[A-Za-z0-9+/=]+)?$' or length(coalesce(d->>'cover','')) > 120000 then raise exception 'QV_IMG'; end if;
if length(d::text) > 3500000 then raise exception 'QV_BIG'; end if;
k := jsonb_array_length(d->'qs');
if k is null or k < 1 or k > 25 then raise exception 'QV_COUNT'; end if;
for e in select * from jsonb_array_elements(d->'qs') loop
if length(trim(coalesce(e->>'q',''))) not between 1 and 400 or jsonb_typeof(e->'a') is distinct from 'array' or jsonb_array_length(e->'a') <> 4 or coalesce((e->>'c')::integer, -1) not between 0 and 3 or length(coalesce(e->>'x','')) > 1000 or coalesce((e->>'t')::integer, 20) not in (10,15,20,30,45,60) then raise exception 'QV_QUESTION'; end if;
if exists (select 1 from jsonb_array_elements_text(e->'a') z where length(trim(z)) not between 1 and 200) then raise exception 'QV_QUESTION'; end if;
if e->>'img' is not null and e->>'img' !~ '^data:image/(jpeg|png|webp);base64,[A-Za-z0-9+/=]+$' then raise exception 'QV_IMG'; end if;
if e->>'aud' is not null and e->>'aud' !~ '^data:audio/[a-z0-9.+-]+;base64,[A-Za-z0-9+/=]+$' then raise exception 'QV_AUD'; end if;
end loop;
if qid is not null then
update public.qv_quizzes set title = trim(d->>'title'), descr = coalesce(d->>'descr',''), cat = d->>'cat', lvl = d->>'lvl', vis = v, cover = nullif(d->>'cover',''), cfg = coalesce(d->'cfg','{}'::jsonb), qs = d->'qs', updated_at = now() where id = qid and owner = u returning id into r;
if r is null then raise exception 'QV_NOTFOUND'; end if;
return r;
end if;
if (select count(*) from public.qv_quizzes where owner = u) >= (case when pro then 100 else 5 end) then raise exception 'QV_LIMIT'; end if;
insert into public.qv_quizzes (owner, title, descr, cat, lvl, vis, cover, cfg, qs) values (u, trim(d->>'title'), coalesce(d->>'descr',''), d->>'cat', d->>'lvl', v, nullif(d->>'cover',''), coalesce(d->'cfg','{}'::jsonb), d->'qs') returning id into r;
return r;
end $$;
create or replace function public.qv_mine() returns json
language sql stable security definer set search_path = public as $$
select coalesce(json_agg(json_build_object('id', id, 'title', title, 'descr', descr, 'cat', cat, 'lvl', lvl, 'vis', vis, 'cover', cover, 'n', jsonb_array_length(qs), 'plays', plays, 'at', updated_at) order by updated_at desc), '[]'::json) from public.qv_quizzes where owner = auth.uid();
$$;
create or replace function public.qv_get(qid uuid) returns json
language sql stable security definer set search_path = public as $$
select json_build_object('id', id, 'title', title, 'descr', descr, 'cat', cat, 'lvl', lvl, 'vis', vis, 'cover', cover, 'mine', owner = auth.uid(), 'cfg', cfg, 'qs', qs) from public.qv_quizzes where id = qid and (owner = auth.uid() or vis = 'all');
$$;
create or replace function public.qv_del(qid uuid) returns void
language sql security definer set search_path = public as $$
delete from public.qv_quizzes where id = qid and owner = auth.uid();
$$;
create or replace function public.qv_public() returns json
language sql stable security definer set search_path = public as $$
select coalesce(json_agg(json_build_object('id', q.id, 'title', q.title, 'descr', q.descr, 'cat', q.cat, 'lvl', q.lvl, 'cover', q.cover, 'n', jsonb_array_length(q.qs), 'by', q.name)), '[]'::json) from (select z.*, p.name from public.qv_quizzes z join public.profiles p on p.id = z.owner where z.vis = 'all' order by z.updated_at desc limit 30) q;
$$;
create or replace function public.qv_seen_get() returns json
language sql stable security definer set search_path = public as $$
select coalesce(json_agg(src), '[]'::json) from public.qv_seen where user_id = auth.uid();
$$;
create or replace function public.qv_seen_add(ids text[]) returns void
language sql security definer set search_path = public as $$
insert into public.qv_seen (user_id, src) select auth.uid(), x from unnest(ids[1:25]) x where auth.uid() is not null and length(x) between 3 and 24 on conflict do nothing;
$$;
revoke all on function public.qv_public(), public.qv_seen_get(), public.qv_seen_add(text[]) from public, anon, authenticated;
grant execute on function public.qv_public(), public.qv_seen_get(), public.qv_seen_add(text[]) to authenticated;
revoke all on function public.qv_ping(), public.qv_sig(text), public.qv_save(uuid, jsonb), public.qv_mine(), public.qv_get(uuid), public.qv_del(uuid) from public, anon, authenticated;
grant execute on function public.qv_ping() to anon, authenticated;
grant execute on function public.qv_save(uuid, jsonb), public.qv_mine(), public.qv_get(uuid), public.qv_del(uuid) to authenticated;
select 'v36a_kurulum_tamam' as durum;
