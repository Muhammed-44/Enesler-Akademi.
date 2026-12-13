alter table public.profiles drop constraint if exists profiles_username_format;
alter table public.profiles add constraint profiles_username_format check (username ~ '^[A-Za-z0-9._]{3,20}$');
create unique index if not exists profiles_username_lower_key on public.profiles (lower(username));
drop index if exists public.profiles_username_key;
create table if not exists public.admin_roles ( user_id uuid primary key references public.profiles(id) on delete cascade, added_by uuid, created_at timestamptz not null default now() );
create table if not exists public.admin_revoked ( user_id uuid primary key references public.profiles(id) on delete cascade, by_id uuid, created_at timestamptz not null default now() );
create table if not exists public.admin_log ( id bigint generated always as identity primary key, actor uuid, actor_name text, action text not null, target uuid, target_name text, detail text, created_at timestamptz not null default now() );
alter table public.admin_roles enable row level security;
alter table public.admin_revoked enable row level security;
alter table public.admin_log enable row level security;
revoke all on public.admin_roles, public.admin_revoked, public.admin_log from anon, authenticated;
create or replace function public.ea_email_hash(uid uuid) returns text
language sql stable security definer set search_path = public, extensions as $$
select encode(extensions.digest(lower(trim(u.email)), 'sha256'), 'hex') from auth.users u where u.id = uid;
$$;
create or replace function public.ea_is_orig_id(uid uuid) returns boolean
language sql stable security definer set search_path = public, extensions as $$
select coalesce(public.ea_email_hash(uid) in ('a5582ca7c92ce28b8e0af40944299d0642319a1475ac7e9e1a3caebd96410a76','43469003ed14baa84e25a0fa6f58cd6021a7d5f51f6dcc37ca08796b9b1e76f5','97ffab8c13919421efb631cf04731fa1c2d40bdc0a55559f82bc195eea1efb78'), false);
$$;
create or replace function public.ea_is_super_id(uid uuid) returns boolean
language sql stable security definer set search_path = public, extensions as $$
select coalesce(public.ea_email_hash(uid) = '8239aa214e884411b9803b8598401615d1bffc539a0aae67df132d135777a1fb', false);
$$;
create or replace function public.ea_is_super() returns boolean
language sql stable security definer set search_path = public as $$
select public.ea_is_super_id(auth.uid());
$$;
create or replace function public.ea_is_producer_id(uid uuid) returns boolean
language sql stable security definer set search_path = public, extensions as $$
select public.ea_is_orig_id(uid) and not exists (select 1 from public.admin_revoked r where r.user_id = uid);
$$;
create or replace function public.ea_is_admin_id(uid uuid) returns boolean
language sql stable security definer set search_path = public as $$
select not public.ea_is_super_id(uid) and (public.ea_is_producer_id(uid) or exists (select 1 from public.admin_roles r where r.user_id = uid));
$$;
create or replace function public.ea_is_admin() returns boolean
language sql stable security definer set search_path = public as $$
select auth.uid() is not null and (public.ea_is_super() or public.ea_is_admin_id(auth.uid()));
$$;
create or replace function public.ea_any_admin_id(uid uuid) returns boolean
language sql stable security definer set search_path = public as $$
select public.ea_is_super_id(uid) or public.ea_is_admin_id(uid);
$$;
create or replace function public.ea_log(act text, tgt uuid, det text) returns void
language plpgsql security definer set search_path = public as $$
begin
insert into public.admin_log (actor, actor_name, action, target, target_name, detail)
values (auth.uid(), (select username from public.profiles where id = auth.uid()), act, tgt, (select username from public.profiles where id = tgt), left(det, 300));
end $$;
select true as v15a_kurulum_tamam;
