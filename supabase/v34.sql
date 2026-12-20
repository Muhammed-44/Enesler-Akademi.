create or replace function public.ea_is_pro_id(uid uuid) returns boolean
language sql stable security definer set search_path = public as $$
select true;
$$;
select 'v34_kurulum_tamam' as durum;
