-- =====================================================================
-- Enesler Akademi — Supabase veritabanı kurulumu
-- Supabase panelinde SQL Editor'e bu dosyanın tamamını yapıştırıp Run'a basın.
-- Tekrar çalıştırmak güvenlidir (var olanları bozmadan günceller).
-- =====================================================================

create extension if not exists pgcrypto with schema extensions;

-- ---------- Tablolar ----------
create table if not exists public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  username    text not null,
  name        text not null,
  role        text not null default 'student' check (role in ('student','teacher')),
  cls         text,
  class_code  text unique,
  teacher_id  uuid references public.profiles(id) on delete set null,
  created_at  timestamptz not null default now(),
  constraint profiles_username_format check (username ~ '^[a-z0-9._]{3,20}$')
);
create unique index if not exists profiles_username_key on public.profiles (username);

create table if not exists public.user_data (
  id          uuid primary key references auth.users(id) on delete cascade,
  data        jsonb not null default '{}'::jsonb,
  updated_at  timestamptz not null default now()
);

create table if not exists public.pokes (
  id             bigint generated always as identity primary key,
  from_id        uuid not null references auth.users(id) on delete cascade,
  to_id          uuid not null references auth.users(id) on delete cascade,
  from_username  text not null,
  from_name      text not null,
  seen           boolean not null default false,
  created_at     timestamptz not null default now()
);
create index if not exists pokes_to_idx   on public.pokes (to_id, created_at desc);
create index if not exists pokes_from_idx on public.pokes (from_id, created_at desc);

-- ---------- Güvenlik kuralları (RLS) ----------
alter table public.profiles  enable row level security;
alter table public.user_data enable row level security;
alter table public.pokes     enable row level security;

-- Profiller: giriş yapmış herkes kullanıcı adı/isim görebilir (dürtme ve liderlik için);
-- herkes yalnızca kendi adını ve sınıfını değiştirebilir. E-posta burada tutulmaz.
drop policy if exists "profiles read" on public.profiles;
create policy "profiles read" on public.profiles for select to authenticated using (true);
drop policy if exists "profiles update own" on public.profiles;
create policy "profiles update own" on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());
revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
grant update (name, cls) on public.profiles to authenticated;

-- İlerleme verisi: herkes yalnızca kendi verisini okur/yazar.
drop policy if exists "data own" on public.user_data;
create policy "data own" on public.user_data for all to authenticated
  using (id = auth.uid()) with check (id = auth.uid());
revoke all on public.user_data from anon, authenticated;
grant select, insert, update on public.user_data to authenticated;

-- Dürtmeler: yalnızca gönderen ve alan görebilir; yalnızca alan "görüldü" yapabilir.
-- Yeni dürtme sadece aşağıdaki poke() fonksiyonuyla eklenir (sınırlamalar orada).
drop policy if exists "pokes read" on public.pokes;
create policy "pokes read" on public.pokes for select to authenticated
  using (to_id = auth.uid() or from_id = auth.uid());
drop policy if exists "pokes seen" on public.pokes;
create policy "pokes seen" on public.pokes for update to authenticated
  using (to_id = auth.uid()) with check (to_id = auth.uid());
revoke all on public.pokes from anon, authenticated;
grant select on public.pokes to authenticated;
grant update (seen) on public.pokes to authenticated;

-- ---------- Yeni kullanıcı: kullanıcı adı, rol, sınıf kodu ----------
-- Kayıttan önce: kullanıcı adını doğrula ve benzersizliğini kontrol et,
-- öğretmen anahtarını sunucuda doğrula ve anahtarın kendisini saklama.
create or replace function public.ea_before_user() returns trigger
language plpgsql security definer set search_path = public, extensions as $$
declare
  m jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  u text;
  r text;
begin
  u := lower(trim(coalesce(m->>'username', '')));
  if u = '' then
    u := 'u' || substr(replace(new.id::text, '-', ''), 1, 10);
  end if;
  if u !~ '^[a-z0-9._]{3,20}$' then
    raise exception 'EA_USERNAME_FORMAT';
  end if;
  if exists (select 1 from public.profiles where username = u) then
    raise exception 'EA_USERNAME_TAKEN';
  end if;
  r := case
         when m->>'role' = 'teacher'
          and encode(extensions.digest(coalesce(m->>'tkey', ''), 'sha256'), 'hex')
              = '6dda81d80d724e57af83ad4c70b98eb7603412a8ab99ac9058b533d26b6a8feb'
         then 'teacher' else 'student' end;
  new.raw_user_meta_data := (m - 'tkey') || jsonb_build_object('username', u, 'role', r);
  return new;
end $$;

-- Kayıttan sonra: profil ve boş ilerleme kaydı oluştur; öğretmene sınıf kodu ver,
-- öğrenciyi sınıf koduyla öğretmenine bağla.
create or replace function public.ea_after_user() returns trigger
language plpgsql security definer set search_path = public, extensions as $$
declare
  m jsonb := new.raw_user_meta_data;
  c text;
  t uuid;
begin
  if m->>'role' = 'teacher' then
    loop
      c := upper(substr(translate(encode(extensions.gen_random_bytes(12), 'base64'), '+/=0O1IL', ''), 1, 6));
      exit when length(c) = 6 and not exists (select 1 from public.profiles where class_code = c);
    end loop;
  else
    select id into t from public.profiles
     where role = 'teacher' and class_code = upper(nullif(trim(m->>'class_code'), ''));
  end if;
  insert into public.profiles (id, username, name, role, cls, class_code, teacher_id)
  values (
    new.id,
    m->>'username',
    coalesce(nullif(trim(left(m->>'name', 30)), ''), m->>'username'),
    m->>'role',
    case when m->>'role' = 'teacher' then 'Öğretmen' else left(m->>'cls', 20) end,
    c,
    t
  );
  insert into public.user_data (id) values (new.id) on conflict do nothing;
  return new;
end $$;

drop trigger if exists ea_before_user on auth.users;
create trigger ea_before_user before insert on auth.users
  for each row execute function public.ea_before_user();
drop trigger if exists ea_after_user on auth.users;
create trigger ea_after_user after insert on auth.users
  for each row execute function public.ea_after_user();

-- ---------- Siteden çağrılan fonksiyonlar ----------
-- Kayıt ekranı: kullanıcı adı boşta mı?
create or replace function public.username_available(u text) returns boolean
language sql stable security definer set search_path = public as $$
  select lower(trim(u)) ~ '^[a-z0-9._]{3,20}$'
     and not exists (select 1 from public.profiles where username = lower(trim(u)));
$$;

-- Kayıt ekranı: öğretmenin verdiği sınıf kodu geçerli mi?
create or replace function public.class_code_valid(c text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles
                  where role = 'teacher' and class_code = upper(trim(c)));
$$;

-- Arkadaşını dürt: aynı kişiyi 2 dakikada bir, toplam saatte 30 dürtme sınırı.
create or replace function public.poke(target text) returns text
language plpgsql security definer set search_path = public as $$
declare
  me public.profiles;
  t  public.profiles;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.id is null then raise exception 'EA_NOT_LOGGED_IN'; end if;
  select * into t from public.profiles where username = lower(trim(both '@ ' from target));
  if t.id is null then raise exception 'EA_NO_USER'; end if;
  if t.id = me.id then raise exception 'EA_SELF'; end if;
  if exists (select 1 from public.pokes
              where from_id = me.id and to_id = t.id
                and created_at > now() - interval '2 minutes') then
    raise exception 'EA_TOO_SOON';
  end if;
  if (select count(*) from public.pokes
       where from_id = me.id and created_at > now() - interval '1 hour') >= 30 then
    raise exception 'EA_LIMIT';
  end if;
  insert into public.pokes (from_id, to_id, from_username, from_name)
  values (me.id, t.id, me.username, me.name);
  return t.name;
end $$;

revoke all on function public.ea_before_user()        from public, anon, authenticated;
revoke all on function public.ea_after_user()         from public, anon, authenticated;
revoke all on function public.poke(text)              from public, anon;
revoke all on function public.username_available(text) from public;
revoke all on function public.class_code_valid(text)    from public;
grant execute on function public.poke(text)               to authenticated;
grant execute on function public.username_available(text) to anon, authenticated;
grant execute on function public.class_code_valid(text)    to anon, authenticated;

-- ---------- Anlık dürtme bildirimi (Realtime) ----------
do $$
begin
  if not exists (select 1 from pg_publication_tables
                  where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'pokes') then
    alter publication supabase_realtime add table public.pokes;
  end if;
end $$;

-- Kurulum tamam. Kontrol: aşağıdaki sorgu "true" döndürmelidir.
select public.username_available('deneme_kullanici') as kurulum_tamam;
