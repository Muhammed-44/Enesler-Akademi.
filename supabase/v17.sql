create or replace function public.super_init() returns boolean
language plpgsql security definer set search_path = public as $$
declare me public.profiles; nm text := U&'ENESLER AKADEM\0130';
begin
if not public.ea_is_super() then return false; end if;
select * into me from public.profiles where id = auth.uid();
if me.id is null then return true; end if;
if me.name is distinct from nm or me.cls is distinct from 'Admin' then
if me.name not in ('Enesler Akademi', nm) then
update public.profiles set points = 0 where id = me.id;
end if;
update public.profiles set name = nm, cls = 'Admin' where id = me.id;
if lower(me.username) <> 'eneslerakademi' and not exists (select 1 from public.profiles where lower(username) = 'eneslerakademi' and id <> me.id) then
update public.profiles set username = 'EneslerAkademi' where id = me.id;
end if;
end if;
return true;
end $$;
revoke all on function public.super_init() from public, anon;
grant execute on function public.super_init() to authenticated;
select true as v17_kurulum_tamam;
