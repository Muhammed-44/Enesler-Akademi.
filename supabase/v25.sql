alter table public.profiles add column if not exists pro_until timestamptz;
alter table public.profiles add column if not exists plan_seen boolean not null default false;
create table if not exists public.pro_codes (code_hash text primary key, days integer not null default 365, used_by uuid references public.profiles(id) on delete set null, used_at timestamptz);
alter table public.pro_codes enable row level security;
revoke all on public.pro_codes from anon, authenticated;
insert into public.pro_codes (code_hash) values
('60c12ce992d63b6bed3f503a0bbd3edb86204a021b14a18c5cc1763759f68e8f'),
('2ef697af587be598472ae74cb172625a535868aceafe664c37d52b6023aa02f9'),
('a5362dc1aed74f08e133f14ab778b58d3070cb1aa752c142be0ee465ef3172d0'),
('ec698460403e50097014c31babc0984fd5a6c5f1ada7a857fb71d6f8472a6610'),
('1aaff49833a5e56cd24bc4e2faf7cfd1fdd73c17fc27f81c8194a8ad64af62e3'),
('d17d42f248b17e99f253d38ceab81a35a9d6a6d612424c7153da5b9986794680'),
('d389a53f69d509dde35dde682850e09eee1a6935bf23ceae26943a261b064ea4'),
('d014d7fa96148af74d1bee9556a0683dee604bac7149446c53ce931852a2c167'),
('9514a364835726050e8df42dd1280f8f4a7e0ece8a984149174bafb8ec2df71e'),
('cbccc7baebf9f3a1ad3ad82a405815588ad53fab0ab270dc45ca4716bc98f530')
on conflict (code_hash) do nothing;
create table if not exists public.pro_tries (id bigint generated always as identity primary key, user_id uuid not null references public.profiles(id) on delete cascade, at timestamptz not null default now());
create index if not exists pro_tries_user_idx on public.pro_tries (user_id, at desc);
alter table public.pro_tries enable row level security;
revoke all on public.pro_tries from anon, authenticated;
create table if not exists public.pro_bonus (user_id uuid not null references public.profiles(id) on delete cascade, day date not null, at timestamptz not null default now(), primary key (user_id, day));
alter table public.pro_bonus enable row level security;
revoke all on public.pro_bonus from anon, authenticated;
create or replace function public.ea_is_pro_id(uid uuid) returns boolean
language sql stable security definer set search_path = public as $$
select public.ea_any_admin_id(uid) or exists (select 1 from public.profiles p where p.id = uid and p.pro_until > now());
$$;
create or replace function public.my_plan() returns json
language sql stable security definer set search_path = public as $$
select json_build_object('pro', public.ea_is_pro_id(p.id), 'exempt', public.ea_any_admin_id(p.id), 'until', p.pro_until, 'seen', p.plan_seen, 'bonus_today', exists (select 1 from public.pro_bonus b where b.user_id = p.id and b.day = (now() at time zone 'Europe/Istanbul')::date), 'bonus_pts', 30 * (select count(*) from public.pro_bonus b where b.user_id = p.id))
from public.profiles p where p.id = auth.uid();
$$;
create or replace function public.set_plan_seen() returns void
language sql security definer set search_path = public as $$
update public.profiles set plan_seen = true where id = auth.uid();
$$;
drop function if exists public.redeem_pro_code(text);
create or replace function public.redeem_pro_code(c text) returns json
language plpgsql security definer set search_path = public, extensions as $$
declare n text := upper(regexp_replace(coalesce(c, ''), '[^A-Za-z0-9]', '', 'g')); h text; d integer; t timestamptz;
begin
if auth.uid() is null then return json_build_object('err', 'login'); end if;
if (select count(*) from public.pro_tries where user_id = auth.uid() and at > now() - interval '1 hour') >= 5 then return json_build_object('err', 'too_many'); end if;
h := encode(extensions.digest(n, 'sha256'), 'hex');
update public.pro_codes set used_by = auth.uid(), used_at = now() where code_hash = h and used_by is null and used_at is null and length(n) between 8 and 40 returning days into d;
if d is null then
insert into public.pro_tries (user_id) values (auth.uid());
if exists (select 1 from public.pro_codes where code_hash = h) then return json_build_object('err', 'used'); end if;
return json_build_object('err', 'bad', 'left', greatest(0, 5 - (select count(*) from public.pro_tries where user_id = auth.uid() and at > now() - interval '1 hour')));
end if;
update public.profiles set pro_until = greatest(coalesce(pro_until, now()), now()) + d * interval '1 day', plan_seen = true where id = auth.uid() returning pro_until into t;
delete from public.pro_tries where user_id = auth.uid();
return json_build_object('ok', true, 'until', t);
end $$;
create or replace function public.claim_pro_bonus() returns boolean
language plpgsql security definer set search_path = public as $$
declare k integer;
begin
if auth.uid() is null or not public.ea_is_pro_id(auth.uid()) then return false; end if;
insert into public.pro_bonus (user_id, day) values (auth.uid(), (now() at time zone 'Europe/Istanbul')::date) on conflict do nothing;
get diagnostics k = row_count;
return k = 1;
end $$;
create or replace function public.admin_pro_codes() returns table (n integer, used boolean, used_by text, used_at timestamptz)
language sql stable security definer set search_path = public as $$
select row_number() over (order by c.code_hash)::integer, c.used_by is not null or c.used_at is not null, p.username, c.used_at
from public.pro_codes c left join public.profiles p on p.id = c.used_by
where public.ea_is_super();
$$;
revoke all on function public.ea_is_pro_id(uuid) from public, anon;
revoke all on function public.my_plan() from public, anon;
revoke all on function public.set_plan_seen() from public, anon;
revoke all on function public.redeem_pro_code(text) from public, anon;
revoke all on function public.claim_pro_bonus() from public, anon;
revoke all on function public.admin_pro_codes() from public, anon;
grant execute on function public.ea_is_pro_id(uuid) to authenticated;
grant execute on function public.my_plan() to authenticated;
grant execute on function public.set_plan_seen() to authenticated;
grant execute on function public.redeem_pro_code(text) to authenticated;
grant execute on function public.claim_pro_bonus() to authenticated;
grant execute on function public.admin_pro_codes() to authenticated;
select true as v25_kurulum_tamam;
