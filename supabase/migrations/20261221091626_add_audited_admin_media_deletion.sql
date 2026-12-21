insert into public.admin_permissions(permission_key,name,description)
values ('media.manage','مدیریت و حذف رسانه‌ها','حذف فایل‌های نامناسب از مخازن رسانه با ثبت دلیل و گزارش مدیریتی')
on conflict (permission_key) do update
set name=excluded.name, description=excluded.description;

drop policy if exists "admins can delete managed media" on storage.objects;
create policy "admins can delete managed media"
on storage.objects for delete to authenticated
using (
  bucket_id in ('profile-photos','worker-portfolio','project-images')
  and public.admin_has_permission('media.manage')
);

create or replace function public.admin_log_media_deletion(
  p_bucket text,
  p_object_name text,
  p_reason text
) returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_reason text := nullif(btrim(coalesce(p_reason,'')), '');
begin
  if (select auth.uid()) is null
     or not public.admin_has_permission('media.manage') then
    raise exception 'insufficient media management permission' using errcode='42501';
  end if;
  if p_bucket not in ('profile-photos','worker-portfolio','project-images') then
    raise exception 'unsupported media bucket' using errcode='22023';
  end if;
  if nullif(btrim(coalesce(p_object_name,'')), '') is null
     or length(p_object_name) > 1024 then
    raise exception 'invalid media object path' using errcode='22023';
  end if;
  if v_reason is null or length(v_reason) < 3 then
    raise exception 'a deletion reason is required' using errcode='22023';
  end if;

  insert into public.admin_activity_logs(actor_user_id,action,target_type,target_id,details)
  values (
    (select auth.uid()),
    'media.deleted',
    'storage_object',
    p_bucket || ':' || p_object_name,
    jsonb_build_object(
      'bucket',p_bucket,
      'object_name',p_object_name,
      'reason',left(v_reason,1000)
    )
  );
  return true;
end;
$function$;

revoke all on function public.admin_log_media_deletion(text,text,text) from public, anon;
grant execute on function public.admin_log_media_deletion(text,text,text) to authenticated;
