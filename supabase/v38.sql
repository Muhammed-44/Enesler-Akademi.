do $do$
declare d text;
begin
d := pg_get_functiondef('public.qv_score(uuid)'::regprocedure);
execute replace(d, 'rank() over (order by score desc)', 'rank() over (order by score desc, (select coalesce(sum(b.ms), 0) from public.qv_resp b where b.player = qv_players.id and b.ok))');
d := pg_get_functiondef('public.qv_me(uuid)'::regprocedure);
execute replace(d, '''score'', p.score, ''r''', '''score'', p.score, ''ms'', case when sh then a.ms end, ''up'', case when sh then (select json_build_object(''n'', y.nick, ''d'', y.score - p.score) from public.qv_players y where y.room = g.id and not y.kicked and y.rnk < p.rnk order by y.rnk desc, y.nick limit 1) end, ''dw'', case when sh then (select p.score - y.score from public.qv_players y where y.room = g.id and not y.kicked and y.rnk > p.rnk order by y.rnk limit 1) end, ''r''');
end $do$;
create or replace function public.qv_leave(tk uuid) returns boolean
language plpgsql security definer set search_path = public as $$
declare p public.qv_players%rowtype;
begin
select * into p from public.qv_players where token = tk and not kicked;
if p.id is null then return false; end if;
delete from public.qv_players where id = p.id and exists (select 1 from public.qv_rooms where id = p.room and phase = 'lobby');
if not found then return false; end if;
perform public.qv_sig('qvh-' || p.room);
return true;
end $$;
revoke all on function public.qv_leave(uuid) from public, anon, authenticated;
grant execute on function public.qv_leave(uuid) to anon, authenticated;
select case when (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and ((proname = 'qv_score' and prosrc like '%sum(b.ms)%') or (proname = 'qv_me' and prosrc like '%''up''%') or proname = 'qv_leave')) = 3 then 'v38_kurulum_tamam' else 'v38_eksik' end as durum;
