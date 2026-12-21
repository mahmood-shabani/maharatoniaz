alter table public.worker_profiles
  add column if not exists admin_disabled_at timestamptz,
  add column if not exists admin_status_reason text;

create or replace function public.admin_set_worker_status(
  p_user_id uuid,
  p_action text,
  p_reason text
) returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_profile public.profiles%rowtype;
  v_worker public.worker_profiles%rowtype;
  v_reason text := nullif(btrim(coalesce(p_reason,'')), '');
  v_old_action text;
begin
  if (select auth.uid()) is null
     or not public.admin_has_permission('users.manage') then
    raise exception 'insufficient admin permission' using errcode='42501';
  end if;
  if p_action not in ('deactivate','reactivate','downgrade','restore_worker') then
    raise exception 'invalid worker action' using errcode='22023';
  end if;
  if v_reason is null or length(v_reason) < 3 then
    raise exception 'reason is required' using errcode='22023';
  end if;

  select * into v_profile from public.profiles where id=p_user_id for update;
  if not found then raise exception 'profile not found' using errcode='P0002'; end if;
  select * into v_worker from public.worker_profiles where user_id=p_user_id for update;
  if not found then raise exception 'worker profile not found' using errcode='P0002'; end if;

  if p_action in ('deactivate','reactivate') then
    update public.worker_profiles
      set is_available=(p_action='reactivate'),
          admin_disabled_at=case when p_action='deactivate' then now() else null end,
          admin_status_reason=v_reason,
          updated_at=now()
      where user_id=p_user_id;
    v_old_action := case when p_action='deactivate' then 'worker.deactivated' else 'worker.reactivated' end;
  else
    if p_action='downgrade' then
      update public.profiles set is_worker=false,updated_at=now() where id=p_user_id;
      delete from public.user_roles where user_id=p_user_id and role='worker';
      insert into public.user_roles(user_id,role) values(p_user_id,'customer')
        on conflict (user_id,role) do nothing;
      update public.worker_profiles set is_available=false,admin_disabled_at=now(),
        admin_status_reason=v_reason,updated_at=now() where user_id=p_user_id;
      v_old_action := 'worker.role_downgraded';
    else
      update public.profiles set is_worker=true,updated_at=now() where id=p_user_id;
      insert into public.user_roles(user_id,role) values(p_user_id,'worker')
        on conflict (user_id,role) do nothing;
      update public.worker_profiles set is_available=true,admin_disabled_at=null,
        admin_status_reason=v_reason,updated_at=now() where user_id=p_user_id;
      v_old_action := 'worker.role_restored';
    end if;
  end if;

  insert into public.admin_activity_logs(actor_user_id,action,target_type,target_id,details)
  values((select auth.uid()),v_old_action,'profile',p_user_id::text,
    jsonb_build_object('reason',v_reason,'action',p_action,'previous_is_worker',v_profile.is_worker,'previous_is_available',v_worker.is_available));

  return jsonb_build_object('user_id',p_user_id,'action',p_action,'is_worker',
    (select is_worker from public.profiles where id=p_user_id),
    'is_available',(select is_available from public.worker_profiles where user_id=p_user_id));
end;
$function$;

revoke all on function public.admin_set_worker_status(uuid,text,text) from public, anon;
grant execute on function public.admin_set_worker_status(uuid,text,text) to authenticated;

create or replace function public.admin_list_users(
  p_search text default null,
  p_user_type text default 'all',
  p_limit integer default 20,
  p_offset integer default 0
) returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $function$
declare
  v_search text := coalesce(nullif(btrim(p_search), ''), '');
  v_type text := coalesce(nullif(p_user_type, ''), 'all');
  v_limit integer := greatest(1, least(coalesce(p_limit, 20), 50));
  v_offset integer := greatest(coalesce(p_offset, 0), 0);
  v_total bigint;
  v_items jsonb;
begin
  if (select auth.uid()) is null or not public.admin_has_permission('users.view') then
    raise exception 'insufficient admin permission' using errcode='42501';
  end if;
  if v_type not in ('all','user','worker') then
    raise exception 'invalid user type' using errcode='22023';
  end if;

  select count(*) into v_total
  from public.profiles p
  where (v_type='all' or (v_type='worker' and p.is_worker=true) or (v_type='user' and p.is_worker=false))
    and (v_search='' or coalesce(p.display_name,'') ilike '%'||v_search||'%' or coalesce(p.phone,'') ilike '%'||v_search||'%');

  select coalesce(jsonb_agg(row_data order by created_at desc),'[]'::jsonb) into v_items
  from (
    select p.created_at,
      jsonb_build_object(
        'id',p.id,'display_name',p.display_name,'phone',p.phone,'is_worker',p.is_worker,
        'worker_available',coalesce(w.is_available,false),
        'admin_disabled_at',w.admin_disabled_at,'admin_status_reason',w.admin_status_reason,
        'city',c.name,'province',c.province,'created_at',p.created_at
      ) as row_data
    from public.profiles p
    left join public.cities c on c.id=p.selected_city_id
    left join public.worker_profiles w on w.user_id=p.id
    where (v_type='all' or (v_type='worker' and p.is_worker=true) or (v_type='user' and p.is_worker=false))
      and (v_search='' or coalesce(p.display_name,'') ilike '%'||v_search||'%' or coalesce(p.phone,'') ilike '%'||v_search||'%')
    order by p.created_at desc limit v_limit offset v_offset
  ) users_page;
  return jsonb_build_object('total',v_total,'items',v_items,'limit',v_limit,'offset',v_offset);
end;
$function$;

revoke all on function public.admin_list_users(text,text,integer,integer) from public, anon;
grant execute on function public.admin_list_users(text,text,integer,integer) to authenticated;