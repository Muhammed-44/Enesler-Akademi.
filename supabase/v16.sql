create table if not exists public.site_edits ( k text primary key check (length(k) between 3 and 400), orig text not null check (length(orig) <= 2000), txt text not null check (length(txt) between 1 and 1000), updated_by uuid, updated_at timestamptz not null default now() );
alter table public.site_edits enable row level security;
revoke all on public.site_edits from anon, authenticated;
create or replace function public.site_edits_get()
returns table (k text, orig text, txt text)
language sql stable security definer set search_path = public as $$
select e.k, e.orig, e.txt from public.site_edits e;
$$;
create or replace function public.site_edit_set(key text, original text, newtext text) returns void
language plpgsql security definer set search_path = public as $$
begin
if not public.ea_is_super() then raise exception 'EA_NOT_SUPER'; end if;
if key is null or length(key) < 3 or length(key) > 400 then raise exception 'EA_BAD_KEY'; end if;
if newtext is null or btrim(newtext) = '' then
delete from public.site_edits where k = key;
perform public.ea_log('site_reset', auth.uid(), left(coalesce(original, ''), 120));
return;
end if;
if length(newtext) > 1000 then raise exception 'EA_TOO_LONG'; end if;
insert into public.site_edits (k, orig, txt, updated_by) values (key, left(coalesce(original, ''), 2000), btrim(newtext), auth.uid())
on conflict (k) do update set txt = excluded.txt, orig = excluded.orig, updated_by = excluded.updated_by, updated_at = now();
perform public.ea_log('site_edit', auth.uid(), left(coalesce(original, ''), 80) || ' -> ' || left(btrim(newtext), 120));
end $$;
revoke all on function public.site_edits_get() from public;
revoke all on function public.site_edit_set(text, text, text) from public, anon;
grant execute on function public.site_edits_get() to anon, authenticated;
grant execute on function public.site_edit_set(text, text, text) to authenticated;
select true as v16_kurulum_tamam;
