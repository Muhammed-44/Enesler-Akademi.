create table if not exists public.homework (
  id          bigint generated always as identity primary key,
  teacher_id  uuid not null references public.profiles(id) on delete cascade,
  student_id  uuid not null references public.profiles(id) on delete cascade,
  title       text not null check (length(title) between 1 and 120),
  body        text not null default '' check (length(body) <= 2000),
  kind        text not null default 'serbest' check (kind in ('serbest','okuma','dinleme','tecvid')),
  ref         text,
  due         date,
  done_at     timestamptz,
  created_at  timestamptz not null default now()
);
create index if not exists homework_student_idx on public.homework (student_id, created_at desc);
create index if not exists homework_teacher_idx on public.homework (teacher_id, created_at desc);

alter table public.homework enable row level security;

drop policy if exists "homework read" on public.homework;
create policy "homework read" on public.homework for select to authenticated
  using (teacher_id = auth.uid() or student_id = auth.uid());
drop policy if exists "homework delete" on public.homework;
create policy "homework delete" on public.homework for delete to authenticated
  using (teacher_id = auth.uid());
grant select, delete on public.homework to authenticated;

create or replace function public.assign_homework(student_ids uuid[], p_title text, p_body text, p_kind text, p_ref text, p_due date)
returns integer
language plpgsql security definer set search_path = public as $$
declare n integer;
begin
  if not exists (select 1 from public.profiles where id = auth.uid() and role = 'teacher') then
    raise exception 'only teachers';
  end if;
  if coalesce(trim(p_title), '') = '' then
    raise exception 'title required';
  end if;
  insert into public.homework (teacher_id, student_id, title, body, kind, ref, due)
  select auth.uid(), p.id, left(trim(p_title), 120), left(coalesce(p_body, ''), 2000),
         coalesce(nullif(p_kind, ''), 'serbest'), nullif(p_ref, ''), p_due
    from public.profiles p
   where p.id = any(student_ids) and p.teacher_id = auth.uid();
  get diagnostics n = row_count;
  return n;
end $$;

create or replace function public.homework_done(hid bigint, done boolean default true)
returns void
language sql security definer set search_path = public as $$
  update public.homework set done_at = case when done then coalesce(done_at, now()) else null end
   where id = hid and student_id = auth.uid();
$$;

create or replace function public.join_class(code text)
returns text
language plpgsql security definer set search_path = public as $$
declare t public.profiles;
begin
  select * into t from public.profiles where role = 'teacher' and class_code = upper(trim(code));
  if t.id is null then
    raise exception 'invalid code';
  end if;
  update public.profiles set teacher_id = t.id where id = auth.uid() and role = 'student';
  return t.name;
end $$;

create or replace function public.teacher_student_data(sid uuid)
returns jsonb
language sql stable security definer set search_path = public as $$
  select d.data from public.user_data d
    join public.profiles p on p.id = d.id
   where d.id = sid and p.teacher_id = auth.uid();
$$;

revoke all on function public.assign_homework(uuid[], text, text, text, text, date) from public, anon;
revoke all on function public.homework_done(bigint, boolean) from public, anon;
revoke all on function public.join_class(text) from public, anon;
revoke all on function public.teacher_student_data(uuid) from public, anon;
grant execute on function public.assign_homework(uuid[], text, text, text, text, date) to authenticated;
grant execute on function public.homework_done(bigint, boolean) to authenticated;
grant execute on function public.join_class(text) to authenticated;
grant execute on function public.teacher_student_data(uuid) to authenticated;

do $$
begin
  if not exists (select 1 from pg_publication_tables
                  where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'homework') then
    alter publication supabase_realtime add table public.homework;
  end if;
end $$;

select count(*) >= 0 as odev_kurulum_tamam from public.homework;
