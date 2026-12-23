do $do$
declare d text;
begin
d := pg_get_functiondef('public.qv_ctl(uuid,text,text,integer,uuid)'::regprocedure);
execute replace(d, 'if n < 4 then', 'if n < (case when public.ea_any_admin_id(auth.uid()) then 1 else 4 end) then');
d := pg_get_functiondef('public.qv_host(uuid,integer)'::regprocedure);
execute replace(d, '''id'', g.id, ''pin''', '''id'', g.id, ''min'', case when public.ea_any_admin_id(auth.uid()) then 1 else 4 end, ''pin''');
d := pg_get_functiondef('public.qv_join(text,text,integer,text,integer)'::regprocedure);
execute replace(d, 'if g.host = u then', 'if g.host = u and not public.ea_any_admin_id(u) then');
d := pg_get_functiondef('public.qv_top()'::regprocedure);
execute replace(d, 'p.score > 0 and r.created_at', 'p.score > 0 and (select count(*) from public.qv_players y where y.room = r.id and not y.kicked) >= 4 and r.created_at');
end $do$;
select case when (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and ((proname in ('qv_ctl','qv_host','qv_join') and prosrc like '%ea_any_admin_id%') or (proname = 'qv_top' and prosrc like '%>= 4%'))) = 4 then 'v37_kurulum_tamam' else 'v37_eksik' end as durum;
