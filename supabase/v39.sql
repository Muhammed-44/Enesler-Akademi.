alter table public.qv_rooms add column if not exists code text;
create table if not exists public.qv_cohosts (room uuid not null references public.qv_rooms(id) on delete cascade, user_id uuid not null references public.profiles(id) on delete cascade, primary key (room, user_id));
create table if not exists public.qv_tries (user_id uuid not null, at timestamptz not null default now());
create index if not exists qv_tries_i on public.qv_tries (user_id, at);
alter table public.qv_cohosts enable row level security;
alter table public.qv_tries enable row level security;
revoke all on public.qv_cohosts, public.qv_tries from public, anon, authenticated;
do $do$
declare d text; h text := '(host = auth.uid() or exists (select 1 from public.qv_cohosts h where h.room = qv_rooms.id and h.user_id = auth.uid()))';
begin
d := pg_get_functiondef('public.qv_ctl(uuid,text,text,integer,uuid)'::regprocedure);
d := replace(d, 'where id = rid and host = auth.uid()', 'where id = rid and ' || h);
d := replace(d, 'ea_any_admin_id(auth.uid())', 'ea_any_admin_id(g.host)');
d := replace(d, 'act not in (''team'',''theme'')', 'act not in (''team'',''theme'',''auto'')');
if position('act = ''auto''' in d) = 0 then
d := replace(d, 'elsif act = ''theme'' then', 'elsif act = ''auto'' then update public.qv_rooms set cfg = jsonb_set(cfg, ''{auto}'', to_jsonb(coalesce(q, 0) = 1)) where id = rid;' || chr(10) || 'elsif act = ''theme'' then');
end if;
execute d;
d := pg_get_functiondef('public.qv_host(uuid,integer)'::regprocedure);
d := replace(d, 'where id = rid and host = auth.uid()', 'where id = rid and ' || h);
d := replace(d, 'ea_any_admin_id(auth.uid())', 'ea_any_admin_id(g.host)');
if position('''own''' in d) = 0 then
d := replace(d, '''id'', g.id, ''min''', '''id'', g.id, ''own'', g.host = auth.uid(), ''min''');
end if;
execute d;
d := pg_get_functiondef('public.qv_active()'::regprocedure);
execute replace(d, 'where host = auth.uid() and', 'where ' || h || ' and');
end $do$;
create or replace function public.qv_code(rid uuid) returns text
language plpgsql security definer set search_path = public as $$
declare c text;
begin
select code into c from public.qv_rooms where id = rid and host = auth.uid() and phase not in ('done','cancelled') for update;
if not found then raise exception 'QV_HOST'; end if;
if c is null then
c := lpad((('x' || substr(replace(gen_random_uuid()::text, '-', ''), 1, 8))::bit(32)::bigint % 100000000)::text, 8, '0');
update public.qv_rooms set code = c where id = rid;
end if;
return c;
end $$;
create or replace function public.qv_board(c text) returns uuid
language plpgsql security definer set search_path = public as $$
declare u uuid := auth.uid(); r uuid;
begin
if u is null then raise exception 'QV_AUTH'; end if;
delete from public.qv_tries where at < now() - interval '1 hour';
if (select count(*) from public.qv_tries where user_id = u and at > now() - interval '10 minutes') >= 8 then raise exception 'QV_TRIES'; end if;
select id into r from public.qv_rooms where code = c and phase not in ('done','cancelled') and touched > now() - interval '6 hours' limit 1;
if r is null then insert into public.qv_tries (user_id) values (u); return null; end if;
insert into public.qv_cohosts (room, user_id) select r, u where not exists (select 1 from public.qv_rooms where id = r and host = u) on conflict do nothing;
return r;
end $$;
revoke all on function public.qv_code(uuid), public.qv_board(text) from public, anon, authenticated;
grant execute on function public.qv_code(uuid), public.qv_board(text) to authenticated;
select case when (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and ((proname in ('qv_ctl','qv_host','qv_active') and prosrc like '%qv_cohosts%') or (proname in ('qv_code','qv_board')))) = 5 then 'v39_kurulum_tamam' else 'v39_eksik' end as durum;
