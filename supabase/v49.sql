insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('profil', 'profil', false, 4194304, array['image/jpeg']) on conflict (id) do update set public = false, file_size_limit = 4194304, allowed_mime_types = array['image/jpeg'];
create or replace function public.ea_hd_can_see(p_path text) returns boolean
language sql stable security definer set search_path = public as $$
select auth.uid() is not null and (split_part(p_path, '/', 1) = auth.uid()::text or exists (select 1 from public.profiles p where p.id::text = split_part(p_path, '/', 1) and p.photo is not null));
$$;
create or replace function public.ea_hd_can_put(p_path text) returns boolean
language sql stable security definer set search_path = public as $$
select auth.uid() is not null and p_path ~ ('^' || auth.uid()::text || '/[0-9a-z]{1,20}\.jpg$') and (select count(*) from storage.objects o where o.bucket_id = 'profil' and o.name like auth.uid()::text || '/%') < 8;
$$;
revoke all on function public.ea_hd_can_see(text) from public, anon;
revoke all on function public.ea_hd_can_put(text) from public, anon;
grant execute on function public.ea_hd_can_see(text) to authenticated;
grant execute on function public.ea_hd_can_put(text) to authenticated;
drop policy if exists ea_hd_sec on storage.objects;
drop policy if exists ea_hd_ekle on storage.objects;
drop policy if exists ea_hd_sil on storage.objects;
create policy ea_hd_sec on storage.objects for select to authenticated using (bucket_id = 'profil' and public.ea_hd_can_see(name));
create policy ea_hd_ekle on storage.objects for insert to authenticated with check (bucket_id = 'profil' and public.ea_hd_can_put(name));
create policy ea_hd_sil on storage.objects for delete to authenticated using (bucket_id = 'profil' and split_part(name, '/', 1) = auth.uid()::text);
create table if not exists public.ea_secrets (k text primary key, v text not null, at timestamptz not null default now());
alter table public.ea_secrets enable row level security;
revoke all on public.ea_secrets from public, anon, authenticated;
grant select on public.ea_secrets to service_role;
create or replace function public.ea_new_key(n integer) returns text
language plpgsql volatile security definer set search_path = public, extensions as $$
declare a constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789'; o text := ''; b bytea; i integer; x integer;
begin
while length(o) < n loop
b := extensions.gen_random_bytes(32);
for i in 0..31 loop
x := get_byte(b, i);
if x < 248 and length(o) < n then o := o || substr(a, x % 31 + 1, 1); end if;
end loop;
end loop;
return o;
end $$;
insert into public.ea_secrets (k, v) values ('ogretmen', public.ea_new_key(15)), ('push', public.ea_new_key(40)) on conflict (k) do nothing;
create or replace function public.teacher_key_ok(k text) returns boolean
language sql stable security definer set search_path = public as $$
select exists (select 1 from public.ea_secrets s where s.k = 'ogretmen' and s.v = upper(regexp_replace(coalesce(teacher_key_ok.k, ''), '[^A-Za-z0-9]', '', 'g')));
$$;
create or replace function public.ea_before_user() returns trigger
language plpgsql security definer set search_path = public, extensions as $$
declare
m jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
u text;
r text;
begin
u := trim(coalesce(m->>'username', ''));
if u = '' then
u := 'u' || substr(replace(new.id::text, '-', ''), 1, 10);
end if;
if u !~ '^[A-Za-z0-9._]{3,20}$' then
raise exception 'EA_USERNAME_FORMAT';
end if;
if exists (select 1 from public.profiles where lower(username) = lower(u)) then
raise exception 'EA_USERNAME_TAKEN';
end if;
if m->>'role' = 'teacher' then
if not public.teacher_key_ok(m->>'tkey') then raise exception 'EA_TKEY'; end if;
r := 'teacher';
else
r := 'student';
end if;
new.raw_user_meta_data := (m - 'tkey') || jsonb_build_object('username', u, 'role', r);
return new;
end $$;
create or replace function public.my_profile() returns json
language sql stable security definer set search_path = public as $$
select row_to_json(p) from public.profiles p where p.id = auth.uid();
$$;
revoke all on public.profiles from public, anon, authenticated;
grant select (id, username, name, role, cls, teacher_id, created_at, points, frame, nframe, photo) on public.profiles to authenticated;
grant update (name, cls) on public.profiles to authenticated;
revoke all on all tables in schema public from anon;
create or replace function public.redeem_pro_code(c text) returns json
language plpgsql security definer set search_path = public, extensions as $$
declare n text := upper(regexp_replace(coalesce(c, ''), '[^A-Za-z0-9]', '', 'g')); h text; d integer; t timestamptz;
begin
if auth.uid() is null then return json_build_object('err', 'login'); end if;
if (select count(*) from public.pro_tries where user_id = auth.uid() and at > now() - interval '1 hour') >= 5 then return json_build_object('err', 'too_many'); end if;
if (select count(*) from public.pro_tries where at > now() - interval '1 hour') >= 100 then return json_build_object('err', 'too_many'); end if;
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
delete from public.pro_codes where used_by is null and used_at is null and code_hash = any (array(select c.code_hash from public.pro_codes c where not exists (select 1 from public.ea_secrets where k = 'pro_yeni')));
insert into public.ea_secrets (k, v) values ('pro_yeni', '1') on conflict (k) do nothing;
create or replace function public.ea_new_pro_codes(n integer default 10) returns setof text
language plpgsql security definer set search_path = public, extensions as $$
declare c text; i integer;
begin
for i in 1..least(greatest(n, 1), 50) loop
c := public.ea_new_key(20);
insert into public.pro_codes (code_hash) values (encode(extensions.digest(c, 'sha256'), 'hex'));
return next regexp_replace(c, '(.{5})(?=.)', '\1-', 'g');
end loop;
end $$;
create or replace function public.ea_push_call(b jsonb) returns void
language plpgsql security definer set search_path = public as $$
begin
perform net.http_post(url := 'https://obmaexhbhkcvcndxbmzt.supabase.co/functions/v1/push', headers := jsonb_build_object('Content-Type', 'application/json', 'apikey', 'sb_publishable_hJRczPfIonEXKeQbwNHj2w_4VdJmE4N', 'x-ea-key', (select v from public.ea_secrets where k = 'push')), body := b);
exception when others then null;
end $$;
select cron.schedule('ea-streak-remind', '0 11,17 * * 1-5', $c$select public.ea_push_call('{"action":"streak"}'::jsonb)$c$);
select cron.schedule('ea-streak-remind-hs', '0 6,16 * * 0,6', $c$select public.ea_push_call('{"action":"streak"}'::jsonb)$c$);
revoke all on function public.ea_new_key(integer), public.ea_new_pro_codes(integer), public.ea_push_call(jsonb), public.my_profile(), public.teacher_key_ok(text), public.redeem_pro_code(text) from public, anon, authenticated;
grant execute on function public.my_profile(), public.redeem_pro_code(text) to authenticated;
grant execute on function public.teacher_key_ok(text) to anon, authenticated;
select case when has_column_privilege('authenticated', 'public.profiles', 'class_code', 'select') or not has_column_privilege('authenticated', 'public.profiles', 'name', 'select') or (select count(*) from pg_policies where schemaname = 'storage' and policyname like 'ea_hd_%') <> 3 then 'v49_eksik' else 'v49_kurulum_tamam' end as sonuc, regexp_replace((select v from public.ea_secrets where k = 'ogretmen'), '(.{5})(?=.)', '\1-', 'g') as yeni_ogretmen_anahtari;
