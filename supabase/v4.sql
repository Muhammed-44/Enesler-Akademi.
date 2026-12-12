drop policy if exists "class messages read" on public.class_messages;
create policy "class messages read" on public.class_messages for select to authenticated using (teacher_id = auth.uid() or public.ea_is_admin() or exists (select 1 from public.profiles p where p.id = auth.uid() and p.teacher_id = class_messages.teacher_id));

create or replace function public.admin_class_list() returns table (teacher_id uuid, name text, username text, class_code text, students bigint, msgs bigint, last_at timestamptz)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_variable
begin
  if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
  return query select t.id, t.name, t.username, t.class_code, (select count(*) from public.profiles s where s.teacher_id = t.id), (select count(*) from public.class_messages m where m.teacher_id = t.id), (select max(m.created_at) from public.class_messages m where m.teacher_id = t.id) from public.profiles t where t.role = 'teacher' order by 7 desc nulls last, 2;
end $$;

create or replace function public.admin_send_class_message(cls uuid, msg text) returns bigint
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare me public.profiles; nid bigint;
begin
  if not public.ea_is_admin() then raise exception 'EA_NOT_ADMIN'; end if;
  select * into me from public.profiles where id = auth.uid();
  if not exists (select 1 from public.profiles where id = cls and role = 'teacher') then raise exception 'EA_NO_CLASS'; end if;
  if coalesce(trim(msg), '') = '' then raise exception 'EA_EMPTY'; end if;
  if exists (select 1 from public.class_messages where sender_id = me.id and created_at > now() - interval '2 seconds') then raise exception 'EA_TOO_FAST'; end if;
  insert into public.class_messages (teacher_id, sender_id, sender_name, sender_username, sender_role, body) values (cls, me.id, me.name, me.username, 'admin', left(trim(msg), 500)) returning id into nid;
  return nid;
end $$;

revoke all on function public.admin_class_list() from public, anon;
revoke all on function public.admin_send_class_message(uuid, text) from public, anon;
grant execute on function public.admin_class_list() to authenticated;
grant execute on function public.admin_send_class_message(uuid, text) to authenticated;

select count(*) >= 0 as v4_kurulum_tamam from public.class_messages;
