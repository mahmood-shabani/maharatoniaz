
create or replace function public.admin_list_categories(
  p_search text default null
) returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare v_items jsonb;
begin
  if (select auth.uid()) is null or not public.admin_has_permission('catalog.manage') then
    raise exception 'insufficient admin permission' using errcode = '42501';
  end if;
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', c.id, 'name', c.name, 'parent_id', c.parent_id,
    'parent_name', parent.name, 'is_active', c.is_active
  ) order by parent.name nulls first, c.name), '[]'::jsonb)
  into v_items
  from public.categories c
  left join public.categories parent on parent.id = c.parent_id
  where coalesce(p_search, '') = ''
     or c.name ilike '%' || p_search || '%'
     or coalesce(parent.name, '') ilike '%' || p_search || '%';
  return jsonb_build_object('items', v_items, 'total', jsonb_array_length(v_items));
end;
$$;

create or replace function public.admin_save_category(
  p_id uuid default null,
  p_name text default null,
  p_parent_id uuid default null,
  p_is_active boolean default true
) returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare v_id uuid;
begin
  if (select auth.uid()) is null or not public.admin_has_permission('catalog.manage') then
    raise exception 'insufficient admin permission' using errcode = '42501';
  end if;
  if nullif(btrim(p_name), '') is null then
    raise exception 'category name is required' using errcode = '22023';
  end if;
  if p_parent_id is not null and p_parent_id = p_id then
    raise exception 'category cannot be its own parent' using errcode = '22023';
  end if;
  if p_id is null then
    insert into public.categories(name, parent_id, is_active)
    values (btrim(p_name), p_parent_id, coalesce(p_is_active, true))
    returning id into v_id;
  else
    update public.categories
       set name = btrim(p_name), parent_id = p_parent_id, is_active = coalesce(p_is_active, true)
     where id = p_id returning id into v_id;
    if v_id is null then raise exception 'category not found' using errcode = 'P0002'; end if;
  end if;
  insert into public.admin_activity_logs(actor_user_id, action, target_type, target_id, details)
  values ((select auth.uid()), case when p_id is null then 'category.created' else 'category.updated' end,
          'category', v_id::text, jsonb_build_object('name', btrim(p_name), 'parent_id', p_parent_id, 'is_active', coalesce(p_is_active, true)));
  return jsonb_build_object('id', v_id);
end;
$$;

create or replace function public.admin_list_projects(
  p_search text default null,
  p_status text default 'all',
  p_limit integer default 20,
  p_offset integer default 0
) returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare v_total bigint; v_items jsonb;
begin
  if (select auth.uid()) is null or not public.admin_has_permission('projects.view') then
    raise exception 'insufficient admin permission' using errcode = '42501';
  end if;
  if coalesce(p_status, 'all') not in ('all','draft','open','assigned','in_progress','completed','cancelled') then
    raise exception 'invalid project status' using errcode = '22023';
  end if;
  select count(*) into v_total
  from public.projects p
  left join public.profiles customer on customer.id = p.customer_id
  where (coalesce(p_status,'all')='all' or p.status=p_status)
    and (coalesce(p_search,'')='' or p.title ilike '%'||p_search||'%' or coalesce(customer.display_name,'') ilike '%'||p_search||'%' or coalesce(customer.phone,'') ilike '%'||p_search||'%');
  select coalesce(jsonb_agg(row_data order by created_at desc),'[]'::jsonb) into v_items
  from (
    select p.created_at, jsonb_build_object(
      'id',p.id,'title',p.title,'description',p.description,'status',p.status,
      'created_at',p.created_at,'budget_min',p.budget_min,'budget_max',p.budget_max,
      'customer_name',customer.display_name,'customer_phone',customer.phone,
      'city',city.name,'province',city.province,'category_name',category.name
    ) as row_data
    from public.projects p
    left join public.profiles customer on customer.id=p.customer_id
    left join public.cities city on city.id=p.city_id
    left join public.categories category on category.id=p.category_id
    where (coalesce(p_status,'all')='all' or p.status=p_status)
      and (coalesce(p_search,'')='' or p.title ilike '%'||p_search||'%' or coalesce(customer.display_name,'') ilike '%'||p_search||'%' or coalesce(customer.phone,'') ilike '%'||p_search||'%')
    order by p.created_at desc
    limit greatest(1,least(coalesce(p_limit,20),50)) offset greatest(coalesce(p_offset,0),0)
  ) page;
  return jsonb_build_object('total',v_total,'items',v_items,'limit',greatest(1,least(coalesce(p_limit,20),50)),'offset',greatest(coalesce(p_offset,0),0));
end;
$$;

create or replace function public.admin_update_project_status(
  p_project_id uuid,
  p_status text
) returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare v_old_status text;
begin
  if (select auth.uid()) is null or not public.admin_has_permission('projects.moderate') then
    raise exception 'insufficient admin permission' using errcode = '42501';
  end if;
  if p_status not in ('draft','open','assigned','in_progress','completed','cancelled') then
    raise exception 'invalid project status' using errcode = '22023';
  end if;
  update public.projects set status=p_status, updated_at=now()
   where id=p_project_id returning status into v_old_status;
  if v_old_status is null then raise exception 'project not found' using errcode = 'P0002'; end if;
  insert into public.admin_activity_logs(actor_user_id,action,target_type,target_id,details)
  values ((select auth.uid()),'project.status_updated','project',p_project_id::text,jsonb_build_object('new_status',p_status));
  return jsonb_build_object('id',p_project_id,'status',p_status);
end;
$$;

revoke all on function public.admin_list_categories(text) from public;
revoke all on function public.admin_save_category(uuid,text,uuid,boolean) from public;
revoke all on function public.admin_list_projects(text,text,integer,integer) from public;
revoke all on function public.admin_update_project_status(uuid,text) from public;
grant execute on function public.admin_list_categories(text) to authenticated;
grant execute on function public.admin_save_category(uuid,text,uuid,boolean) to authenticated;
grant execute on function public.admin_list_projects(text,text,integer,integer) to authenticated;
grant execute on function public.admin_update_project_status(uuid,text) to authenticated;
