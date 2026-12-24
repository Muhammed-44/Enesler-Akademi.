do $do$
declare d text;
begin
d := pg_get_functiondef('public.qv_save(uuid,jsonb)'::regprocedure);
if position('86400' in d) = 0 then
d := replace(d, 'coalesce((e->>''t'')::integer, 20) not between 10 and 120', '(coalesce((e->>''t'')::integer, 20) not between 10 and 120 and (e->>''t'')::integer <> 86400) or coalesce((d->''cfg''->>''t'')::integer, 20) not in (10,15,20,30,45,60,120,86400)');
execute d;
end if;
d := pg_get_functiondef('public.qv_power(uuid,integer,jsonb)'::regprocedure);
if position('86400' in d) = 0 then
d := replace(d, 't + interval ''4 seconds''', 't + make_interval(secs => case when s.t >= 86400 then 15 else greatest(4, round(s.t * 0.2)) end)');
d := replace(d, 'q_end + interval ''10 seconds''', 'q_end + make_interval(secs => case when s.t >= 86400 then 0 else greatest(10, round(s.t * 0.5)) end)');
execute d;
end if;
d := pg_get_functiondef('public.qv_pwscore(uuid,integer)'::regprocedure);
if position('86400' in d) = 0 then
d := replace(d, '9, 12, 13) order', '9, 12, 13, 15) order');
d := replace(d, 'r.k = 9 then n := greatest(0, 1000 - r.pts);', 'r.k = 9 then n := (case when exists (select 1 from public.qv_questions z where z.room = rid and z.i = qv_pwscore.q and z.t >= 86400) then 200 else greatest(0, 1000 - r.pts) end);
elsif r.ok and r.k = 15 then n := 300;');
execute d;
end if;
end $do$;
create or replace function public.qv_ver() returns integer
language sql immutable set search_path = public as $$
select 47;
$$;
revoke all on function public.qv_ver() from public, anon, authenticated;
grant execute on function public.qv_ver() to anon, authenticated;
select case when (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and ((proname = 'qv_save' and prosrc like '%86400%') or (proname = 'qv_power' and prosrc like '%s.t * 0.2%' and prosrc like '%s.t * 0.5%') or (proname = 'qv_pwscore' and prosrc like '%r.k = 15%' and prosrc like '%13, 15)%'))) = 3 and public.qv_ver() = 47 then 'v47_kurulum_tamam' else 'v47_eksik' end as sonuc;
