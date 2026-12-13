alter table public.profiles add column if not exists photo text;
alter table public.profiles drop constraint if exists profiles_photo_fmt;
alter table public.profiles add constraint profiles_photo_fmt check (photo is null or (length(photo) <= 60000 and photo ~ '^data:image/(jpeg|png|webp);base64,[A-Za-z0-9+/=]+$'));
create or replace function public.set_my_photo(p text) returns void
language plpgsql security definer set search_path = public as $$
declare me uuid; v text;
begin
  me := auth.uid();
  if me is null then raise exception 'EA_AUTH'; end if;
  v := nullif(btrim(coalesce(p, '')), '');
  if v is not null and (length(v) > 60000 or v !~ '^data:image/(jpeg|png|webp);base64,[A-Za-z0-9+/=]+$') then raise exception 'EA_BAD_PHOTO'; end if;
  update public.profiles set photo = v where id = me;
end $$;
revoke all on function public.set_my_photo(text) from public, anon;
grant execute on function public.set_my_photo(text) to authenticated;
select true as v11_kurulum_tamam;
