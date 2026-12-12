alter table public.class_messages add column if not exists has_img boolean not null default false;
alter table public.class_messages add column if not exists pinned_at timestamptz;
alter table public.class_messages add column if not exists pinned_by uuid;
alter table public.class_messages drop constraint if exists class_messages_body_check;
alter table public.class_messages add constraint class_messages_body_check check (length(body) <= 500);

create table if not exists public.class_images ( msg_id bigint primary key references public.class_messages(id) on delete cascade, teacher_id uuid not null, data text not null check (length(data) <= 700000) );
alter table public.class_images enable row level security;
drop policy if exists "class images read" on public.class_images;
create policy "class images read" on public.class_images for select to authenticated using (teacher_id = auth.uid() or public.ea_is_admin() or exists (select 1 from public.profiles p where p.id = auth.uid() and p.teacher_id = class_images.teacher_id));
revoke all on public.class_images from anon, authenticated;
grant select on public.class_images to authenticated;

create table if not exists public.class_msg_hidden ( user_id uuid not null references public.profiles(id) on delete cascade, msg_id bigint not null references public.class_messages(id) on delete cascade, primary key (user_id, msg_id) );
alter table public.class_msg_hidden enable row level security;
drop policy if exists "hidden own" on public.class_msg_hidden;
create policy "hidden own" on public.class_msg_hidden for select to authenticated using (user_id = auth.uid());
revoke all on public.class_msg_hidden from anon, authenticated;
grant select on public.class_msg_hidden to authenticated;

create or replace function public.send_class_message2(msg text, img text default null, cls uuid default null) returns bigint
language plpgsql security definer set search_path = public as $$
declare me public.profiles; target uuid; nid bigint; role_out text;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.id is null then raise exception 'EA_NO_PROFILE'; end if;
  if exists (select 1 from public.bans where user_id = me.id and until > now()) then raise exception 'EA_BANNED'; end if;
  role_out := me.role;
  if cls is not null and public.ea_is_admin() then
    if not exists (select 1 from public.profiles where id = cls and role = 'teacher') then raise exception 'EA_NO_CLASS'; end if;
    target := cls;
    if cls <> me.id then role_out := 'admin'; end if;
  elsif me.role = 'teacher' then target := me.id;
  else target := me.teacher_id;
  end if;
  if target is null then raise exception 'EA_NO_CLASS'; end if;
  msg := left(coalesce(trim(msg), ''), 500);
  if msg = '' and img is null then raise exception 'EA_EMPTY'; end if;
  if img is not null and (length(img) > 700000 or img !~ '^data:image/(jpeg|png|webp);base64,') then raise exception 'EA_BAD_IMAGE'; end if;
  if exists (select 1 from public.class_messages where sender_id = me.id and created_at > now() - interval '2 seconds') then raise exception 'EA_TOO_FAST'; end if;
  insert into public.class_messages (teacher_id, sender_id, sender_name, sender_username, sender_role, body, has_img) values (target, me.id, me.name, me.username, role_out, msg, img is not null) returning id into nid;
  if img is not null then insert into public.class_images (msg_id, teacher_id, data) values (nid, target, img); end if;
  return nid;
end $$;

create or replace function public.pin_class_message(mid bigint, pin boolean) returns void
language plpgsql security definer set search_path = public as $$
declare t uuid;
begin
  select teacher_id into t from public.class_messages where id = mid;
  if t is null then raise exception 'EA_NOT_FOUND'; end if;
  if not (t = auth.uid() or public.ea_is_admin()) then raise exception 'EA_NOT_ALLOWED'; end if;
  update public.class_messages set pinned_at = case when pin then now() else null end, pinned_by = case when pin then auth.uid() else null end where id = mid;
end $$;

create or replace function public.hide_class_message(mid bigint) returns void
language sql security definer set search_path = public as $$
  insert into public.class_msg_hidden (user_id, msg_id) select auth.uid(), id from public.class_messages where id = mid on conflict do nothing;
$$;

revoke all on function public.send_class_message2(text, text, uuid) from public, anon;
revoke all on function public.pin_class_message(bigint, boolean) from public, anon;
revoke all on function public.hide_class_message(bigint) from public, anon;
grant execute on function public.send_class_message2(text, text, uuid) to authenticated;
grant execute on function public.pin_class_message(bigint, boolean) to authenticated;
grant execute on function public.hide_class_message(bigint) to authenticated;

select count(*) >= 0 as v5_kurulum_tamam from public.class_images;
