alter table public.profiles add column if not exists frame text;
alter table public.profiles add column if not exists nframe text;
alter table public.profiles drop constraint if exists profiles_frame_fmt;
alter table public.profiles add constraint profiles_frame_fmt check (frame is null or frame ~ '^[a-z]{1,12}$');
alter table public.profiles drop constraint if exists profiles_nframe_fmt;
alter table public.profiles add constraint profiles_nframe_fmt check (nframe is null or nframe ~ '^[a-z]{1,12}$');
create or replace function public.ea_profile_name_guard() returns trigger language plpgsql as $$
begin
  if new.name is null or new.name ~ '@' or btrim(new.name) = '' then
    new.name := new.username;
  end if;
  return new;
end $$;
drop trigger if exists profiles_name_guard on public.profiles;
create trigger profiles_name_guard before insert or update of name on public.profiles for each row execute function public.ea_profile_name_guard();
update public.profiles set name = username where name ~ '@' or btrim(name) = '';
create or replace function public.set_my_look(f text, nf text) returns void
language plpgsql security definer set search_path = public as $$
declare me public.profiles; f2 text; nf2 text;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.id is null then raise exception 'EA_AUTH'; end if;
  f2 := nullif(lower(btrim(coalesce(f, ''))), '');
  nf2 := nullif(lower(btrim(coalesce(nf, ''))), '');
  if f2 is not null and f2 !~ '^[a-z]{1,12}$' then f2 := null; end if;
  if nf2 is not null and nf2 !~ '^[a-z]{1,12}$' then nf2 := null; end if;
  if f2 = 'tea' and me.role <> 'teacher' and not public.ea_is_admin_id(me.id) then f2 := 'stu'; end if;
  update public.profiles set frame = f2, nframe = nf2 where id = me.id;
end $$;
revoke all on function public.set_my_look(text, text) from public, anon;
grant execute on function public.set_my_look(text, text) to authenticated;
select true as v8_kurulum_tamam;
