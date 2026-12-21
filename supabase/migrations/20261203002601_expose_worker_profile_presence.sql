create or replace function public.admin_list_users(
  p_search text default null,
  p_user_type text default 'all',
  p_limit integer default 20,
  p_offset integer default 0
) returns jsonb
language plpgsql stable security definer set search_path=''
as $function$
declare
  v_search text:=coalesce(nullif(btrim(p_search),''),'');
  v_type text:=coalesce(nullif(p_user_type,''),'all');
  v_limit integer:=greatest(1,least(coalesce(p_limit,20),50));
  v_offset integer:=greatest(coalesce(p_offset,0),0);
  v_total bigint; v_items jsonb;
begin
  if (select auth.uid()) is null or not public.admin_has_permission('users.view') then
    raise exception 'insufficient admin permission' using errcode='42501';
  end if;
  if v_type not in ('all','user','worker') then raise exception 'invalid user type' using errcode='22023'; end if;
  select count(*) into v_total from public.profiles p
  where (v_type='all' or (v_type='worker' and p.is_worker=true) or (v_type='user' and p.is_worker=false))
    and (v_search='' or coalesce(p.display_name,'') ilike '%'||v_search||'%' or coalesce(p.phone,'') ilike '%'||v_search||'%');
  select coalesce(jsonb_agg(row_data order by created_at desc),'[]'::jsonb) into v_items
  from (
    select p.created_at,jsonb_build_object(
      'id',p.id,'display_name',p.display_name,'phone',p.phone,'is_worker',p.is_worker,
      'worker_available',coalesce(w.is_available,false),'has_worker_profile',(w.id is not null),
      'admin_disabled_at',w.admin_disabled_at,'admin_status_reason',w.admin_status_reason,
      'city',c.name,'province',c.province,'created_at',p.created_at
    ) as row_data
    from public.profiles p left join public.cities c on c.id=p.selected_city_id
    left join public.worker_profiles w on w.user_id=p.id
    where (v_type='all' or (v_type='worker' and p.is_worker=true) or (v_type='user' and p.is_worker=false))
      and (v_search='' or coalesce(p.display_name,'') ilike '%'||v_search||'%' or coalesce(p.phone,'') ilike '%'||v_search||'%')
    order by p.created_at desc limit v_limit offset v_offset
  ) users_page;
  return jsonb_build_object('total',v_total,'items',v_items,'limit',v_limit,'offset',v_offset);
end;
$function$;
revoke all on function public.admin_list_users(text,text,integer,integer) from public,anon;
grant execute on function public.admin_list_users(text,text,integer,integer) to authenticated;