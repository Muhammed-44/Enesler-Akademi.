alter table public.class_settings add column if not exists gdesc text;
alter table public.class_settings drop constraint if exists class_settings_gdesc_check;
alter table public.class_settings add constraint class_settings_gdesc_check check (gdesc is null or length(gdesc) <= 300);
create or replace function public.set_class_desc(cls uuid, d text) returns void
language plpgsql security definer set search_path = public as $$
begin
if not public.ea_can_mod(cls) then raise exception 'EA_NOT_ALLOWED'; end if;
insert into public.class_settings (teacher_id, gdesc, updated_at) values (cls, nullif(left(trim(coalesce(d, '')), 300), ''), now()) on conflict (teacher_id) do update set gdesc = excluded.gdesc, updated_at = now();
end $$;
revoke all on function public.set_class_desc(uuid, text) from public, anon;
grant execute on function public.set_class_desc(uuid, text) to authenticated;
select true as v19_kurulum_tamam;
