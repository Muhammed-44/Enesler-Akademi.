create or replace function public.mail_recipients(scope text, uids uuid[] default null)
returns table (email text, username text)
language sql stable security definer set search_path = public as $$
select u.email::text, p.username
from public.profiles p join auth.users u on u.id = p.id
where u.email is not null
and not exists (select 1 from public.bans b where b.user_id = p.id and b.until > now())
and case scope
when 'all' then true
when 'students' then p.role = 'student' and not public.ea_any_admin_id(p.id)
when 'teachers' then p.role = 'teacher'
when 'admins' then public.ea_any_admin_id(p.id)
when 'users' then p.id = any(coalesce(uids, '{}'::uuid[]))
else false end;
$$;
revoke all on function public.mail_recipients(text, uuid[]) from public, anon, authenticated;
grant execute on function public.mail_recipients(text, uuid[]) to service_role;
select true as v18_kurulum_tamam;
