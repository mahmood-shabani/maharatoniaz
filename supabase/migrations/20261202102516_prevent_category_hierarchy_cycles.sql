create or replace function public.admin_save_category(p_id uuid default null,p_name text default null,p_parent_id uuid default null,p_is_active boolean default true)
returns jsonb language plpgsql security definer set search_path = ''
as $$
declare v_id uuid;
begin
  if (select auth.uid()) is null or not public.admin_has_permission('catalog.manage') then
    raise exception 'insufficient admin permission' using errcode = '42501';
  end if;
  if nullif(btrim(p_name),'') is null then raise exception 'category name is required' using errcode = '22023'; end if;
  if p_id is not null and p_parent_id is not null and exists (
    with recursive descendants(id) as (
      select p_id
      union all
      select c.id from public.categories c join descendants d on c.parent_id=d.id
    ) select 1 from descendants where id=p_parent_id
  ) then raise exception 'category hierarchy cycle is not allowed' using errcode = '22023'; end if;
  if p_id is null then
    insert into public.categories(name,parent_id,is_active) values(btrim(p_name),p_parent_id,coalesce(p_is_active,true)) returning id into v_id;
  else
    update public.categories set name=btrim(p_name),parent_id=p_parent_id,is_active=coalesce(p_is_active,true) where id=p_id returning id into v_id;
    if v_id is null then raise exception 'category not found' using errcode = 'P0002'; end if;
  end if;
  insert into public.admin_activity_logs(actor_user_id,action,target_type,target_id,details)
  values((select auth.uid()),case when p_id is null then 'category.created' else 'category.updated' end,'category',v_id::text,jsonb_build_object('name',btrim(p_name),'parent_id',p_parent_id,'is_active',coalesce(p_is_active,true)));
  return jsonb_build_object('id',v_id);
end;
$$;