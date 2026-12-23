alter table public.qv_resp add column if not exists txt text;
alter table public.qv_resp drop constraint if exists qv_resp_opt_check;
alter table public.qv_resp add constraint qv_resp_opt_check check (opt between 0 and 255);
create or replace function public.qv_ver() returns integer
language sql immutable set search_path = public as $$
select 40;
$$;
create or replace function public.qv_nrm(s text) returns text
language sql immutable set search_path = public as $$
select trim(trailing '.' from regexp_replace(lower(translate(coalesce(s, ''), E'\u0130I\u0131\u015E\u015F\u011E\u011F\u00DC\u00FC\u00D6\u00F6\u00C7\u00E7\u00C2\u00E2\u00CE\u00EE\u00DB\u00FB\u2212,', 'iiissgguuooccaaiiuu-.')), E'[\\s''\u2019"()]', '', 'g'));
$$;
create or replace function public.qv_yaz(tk uuid, q integer, s text) returns json
language plpgsql security definer set search_path = public as $$
declare p public.qv_players%rowtype; g public.qv_rooms%rowtype; t timestamptz;
begin
select * into p from public.qv_players where token = tk and not kicked;
if p.id is null then raise exception 'QV_TOKEN'; end if;
select * into g from public.qv_rooms where id = p.room for share;
t := clock_timestamp();
if length(trim(coalesce(s, ''))) = 0 or g.phase <> 'question' or g.qi <> q or g.paused_at is not null or t < g.q_start or t > g.q_end then return json_build_object('ok', false); end if;
insert into public.qv_resp (room, i, player, opt, ms, txt) values (g.id, g.qi, p.id, 0, (extract(epoch from t - g.q_start) * 1000)::integer, left(trim(s), 60)) on conflict do nothing;
perform public.qv_sig('qvh-' || g.id);
return json_build_object('ok', true, 'opt', 0);
end $$;
do $do$
declare d text;
begin
d := pg_get_functiondef('public.qv_save(uuid,jsonb)'::regprocedure);
d := replace(d, '-1) not between 0 and 3 or', '-1) not between 0 and (case when e->>''kd'' is null then 3 else 255 end) or (e->>''kd'' is not null and (e->>''kd'' not in (''es'',''si'',''dy'',''ac'') or length((e->''L'')::text) > 800 or length((e->''acc'')::text) > 600)) or');
d := replace(d, 'not in (10,15,20,30,45,60)', 'not between 10 and 120');
execute d;
d := pg_get_functiondef('public.qv_open(uuid)'::regprocedure);
d := replace(d, 'then random() else o end loop', 'then coalesce((v->>''t'')::integer, (z.cfg->>''t'')::integer, 20) else o end, random() loop');
d := replace(d, 'if coalesce((z.cfg->>''mixa'')', 'if e->>''kd'' is null and coalesce((z.cfg->>''mixa'')');
d := replace(d, 'array_position(ord, (e->>''c'')::integer) - 1', 'case when e->>''kd'' is null then array_position(ord, (e->>''c'')::integer) - 1 else (e->>''c'')::integer end');
d := replace(d, '''ty'', e->''ty'')', '''ty'', e->''ty'', ''kd'', e->''kd'', ''L'', e->''L'', ''acc'', e->''acc'')');
execute d;
d := pg_get_functiondef('public.qv_score(uuid)'::regprocedure);
execute replace(d, 'set ok = (opt = s.c) where', 'set ok = (case when s.ex->>''kd'' = ''ac'' then coalesce(public.qv_nrm(txt) in (select public.qv_nrm(z) from jsonb_array_elements_text(s.ex->''acc'') z), false) else opt = s.c end) where');
d := pg_get_functiondef('public.qv_host(uuid,integer)'::regprocedure);
d := replace(d, '''a'', s.a, ''t''', '''a'', case when s.ex->>''kd'' = ''ac'' and not sh then ''[]''::jsonb else s.a end, ''t''');
d := replace(d, '''ex'', s.ex, ''c''', '''ex'', case when sh then s.ex else s.ex - ''acc'' end, ''c''');
execute d;
d := pg_get_functiondef('public.qv_me(uuid)'::regprocedure);
if position('''kd''' in d) = 0 then
execute replace(d, '''opt'', a.opt,', '''opt'', a.opt, ''kd'', (select z.ex->>''kd'' from public.qv_questions z where z.room = g.id and z.i = g.qi),');
end if;
d := pg_get_functiondef('public.qv_answer(uuid,integer,integer)'::regprocedure);
execute replace(d, 'o not between 0 and 3', 'o not between 0 and 255');
d := pg_get_functiondef('public.qv_report(uuid)'::regprocedure);
execute replace(d, 'a.ms, a.pts)', 'a.ms, a.pts, a.txt)');
end $do$;
revoke all on function public.qv_ver(), public.qv_nrm(text), public.qv_yaz(uuid, integer, text) from public, anon, authenticated;
grant execute on function public.qv_ver(), public.qv_yaz(uuid, integer, text) to anon, authenticated;
select case when (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and ((proname in ('qv_open','qv_save','qv_score','qv_host','qv_me') and prosrc like '%''kd''%') or (proname = 'qv_answer' and prosrc like '%255%') or (proname = 'qv_report' and prosrc like '%a.txt%') or proname in ('qv_yaz','qv_ver'))) = 9 then 'v40_kurulum_tamam' else 'v40_eksik' end as durum;
