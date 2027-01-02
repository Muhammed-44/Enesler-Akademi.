create table if not exists public.ses_kota (
gun date not null,
user_id uuid not null references auth.users (id) on delete cascade,
n int not null default 0,
primary key (gun, user_id)
);
alter table public.ses_kota enable row level security;
revoke all on table public.ses_kota from public, anon, authenticated;
create or replace function public.ses_al(uid uuid, k int) returns boolean
language plpgsql security definer set search_path = public as $$
declare g date := (now() at time zone 'Europe/Istanbul')::date; a int; t int;
begin
delete from public.ses_kota where gun < g - 7;
if not coalesce(public.ea_any_admin_id(uid), false) then
select coalesce(sum(n), 0), coalesce(sum(n) filter (where user_id = uid), 0) into t, a from public.ses_kota where gun = g;
if a + k > 5000 or t + k > 50000 then
return false;
end if;
end if;
insert into public.ses_kota (gun, user_id, n) values (g, uid, k) on conflict (gun, user_id) do update set n = ses_kota.n + excluded.n;
return true;
end $$;
revoke all on function public.ses_al(uuid, int) from public, anon, authenticated;
grant execute on function public.ses_al(uuid, int) to service_role;
select true as v53_kurulum_tamam;
