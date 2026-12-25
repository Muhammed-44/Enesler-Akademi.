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
select case when exists (select 1 from storage.buckets where id = 'profil' and not public) and (select count(*) from pg_policies where schemaname = 'storage' and policyname in ('ea_hd_sec', 'ea_hd_ekle', 'ea_hd_sil')) = 3 then 'v48_kurulum_tamam' else 'v48_eksik' end as sonuc;
