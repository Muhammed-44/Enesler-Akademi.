create or replace function public.send_class_message3(msg text, att text default null, att_name text default null, cls uuid default null) returns bigint
language plpgsql security definer set search_path = public as $$
#variable_conflict use_variable
declare me public.profiles; target uuid; nid bigint; role_out text; is_img boolean := false; fmime text; fname text; u record; n int := 0;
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
  if not public.ea_can_mod(target) then
    if exists (select 1 from public.class_settings where teacher_id = target and admins_only) then raise exception 'EA_ADMINS_ONLY'; end if;
    if exists (select 1 from public.class_mutes where teacher_id = target and user_id = me.id and until > now()) then raise exception 'EA_MUTED'; end if;
  end if;
  msg := left(coalesce(trim(msg), ''), 500);
  if msg = '' and att is null then raise exception 'EA_EMPTY'; end if;
  if att is not null then
    if att ~ '^data:image/(jpeg|png|webp);base64,' then
      if length(att) > 700000 then raise exception 'EA_BAD_FILE'; end if;
      is_img := true;
    elsif att ~ '^data:[a-z0-9.+-]+/[a-z0-9.+-]+;base64,' and att !~ '^data:(text/html|text/javascript|text/x-sh|application/xhtml|image/svg|application/javascript|application/x-javascript|application/ecmascript|application/x-msdownload|application/x-msdos-program|application/x-msi|application/x-ms-installer|application/vnd\.android\.package-archive|application/java-archive|application/x-sh|application/x-bat|application/x-executable|application/x-dosexec)' and lower(coalesce(att_name, '')) !~ '\.(apk|aab|exe|bat|cmd|com|msi|scr|vbs|vbe|js|mjs|jar|sh|htm|html|xhtml|svg|ps1|lnk|dll|hta|reg|wsf)$' then
      if length(att) > 41000000 then raise exception 'EA_BAD_FILE'; end if;
      fmime := substring(att from '^data:([^;]+);');
      fname := left(regexp_replace(coalesce(nullif(trim(att_name), ''), 'dosya'), '[\\/<>:"|?*]', '_', 'g'), 120);
    else raise exception 'EA_BAD_FILE';
    end if;
  end if;
  if exists (select 1 from public.class_messages where sender_id = me.id and created_at > now() - interval '2 seconds') then raise exception 'EA_TOO_FAST'; end if;
  insert into public.class_messages (teacher_id, sender_id, sender_name, sender_username, sender_role, body, has_img, file_name, file_mime) values (target, me.id, me.name, me.username, role_out, msg, is_img, fname, fmime) returning id into nid;
  if att is not null then insert into public.class_images (msg_id, teacher_id, data, name, mime) values (nid, target, att, fname, coalesce(fmime, substring(att from '^data:([^;]+);'))); end if;
  for u in select distinct p.id from public.profiles p where p.username in (select lower(m[1]) from regexp_matches(msg, '@([A-Za-z0-9._]{3,20})', 'g') as m) and p.id <> me.id and (p.id = target or p.teacher_id = target or public.ea_is_admin_id(p.id)) loop
    n := n + 1;
    exit when n > 10;
    insert into public.notifs (to_id, from_id, kind, from_username, from_name, extra) values (u.id, me.id, 'mention', me.username, me.name, left(msg, 80));
  end loop;
  return nid;
end $$;
select true as v13_kurulum_tamam;
