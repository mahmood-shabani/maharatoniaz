-- Admin audit, worker verification, and owner-controlled admin management.
create or replace function public.admin_list_activity(p_limit integer default 50,p_offset integer default 0)
returns jsonb language plpgsql stable security definer set search_path=''
as $$
declare v_items jsonb; v_total bigint;
begin
 if (select auth.uid()) is null or not public.admin_has_permission('audit.view') then raise exception 'insufficient admin permission' using errcode='42501'; end if;
 select count(*) into v_total from public.admin_activity_logs;
 select coalesce(jsonb_agg(x.item order by x.created_at desc),'[]'::jsonb) into v_items from (
  select l.created_at,jsonb_build_object('id',l.id,'actor_user_id',l.actor_user_id,'actor_email',u.email,'action',l.action,'target_type',l.target_type,'target_id',l.target_id,'details',l.details,'created_at',l.created_at) item
  from public.admin_activity_logs l left join auth.users u on u.id=l.actor_user_id
  order by l.created_at desc limit greatest(1,least(coalesce(p_limit,50),100)) offset greatest(coalesce(p_offset,0),0)
 ) x;
 return jsonb_build_object('total',v_total,'items',v_items,'limit',greatest(1,least(coalesce(p_limit,50),100)),'offset',greatest(coalesce(p_offset,0),0));
end $$;

create or replace function public.admin_list_verifications(p_status text default 'pending',p_type text default 'all',p_search text default null)
returns jsonb language plpgsql stable security definer set search_path=''
as $$
declare v_items jsonb;
begin
 if (select auth.uid()) is null or not public.admin_has_permission('workers.verify') then raise exception 'insufficient admin permission' using errcode='42501'; end if;
 if coalesce(p_status,'pending') not in ('all','pending','approved','rejected') then raise exception 'invalid verification status' using errcode='22023'; end if;
 if coalesce(p_type,'all') not in ('all','identity','documents','field') then raise exception 'invalid verification type' using errcode='22023'; end if;
 select coalesce(jsonb_agg(jsonb_build_object('id',v.id,'worker_profile_id',wp.id,'user_id',wp.user_id,'worker_name',p.display_name,'phone',p.phone,'profession',wp.profession,'verification_type',v.verification_type,'status',v.status,'created_at',v.created_at,'verified_at',v.verified_at,'notes',v.notes,'identity_verified',wp.identity_verified,'documents_verified',wp.documents_verified,'field_verified',wp.field_verified) order by v.created_at desc),'[]'::jsonb) into v_items
 from public.verifications v join public.worker_profiles wp on wp.id=v.worker_id left join public.profiles p on p.id=wp.user_id
 where (coalesce(p_status,'pending')='all' or v.status=p_status)
 and (coalesce(p_type,'all')='all' or v.verification_type=p_type)
 and (coalesce(p_search,'')='' or coalesce(p.display_name,'') ilike '%'||p_search||'%' or coalesce(p.phone,'') ilike '%'||p_search||'%' or coalesce(wp.profession,'') ilike '%'||p_search||'%');
 return jsonb_build_object('items',v_items,'total',jsonb_array_length(v_items));
end $$;

create or replace function public.admin_review_verification(p_verification_id uuid,p_status text,p_notes text default null)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_worker uuid; v_type text;
begin
 if (select auth.uid()) is null or not public.admin_has_permission('workers.verify') then raise exception 'insufficient admin permission' using errcode='42501'; end if;
 if p_status not in ('approved','rejected') then raise exception 'invalid review status' using errcode='22023'; end if;
 update public.verifications set status=p_status,notes=nullif(btrim(coalesce(p_notes,'')),''),verified_at=now()
 where id=p_verification_id returning worker_id,verification_type into v_worker,v_type;
 if v_worker is null then raise exception 'verification not found' using errcode='P0002'; end if;
 if v_type='identity' then update public.worker_profiles set identity_verified=(p_status='approved'),updated_at=now() where id=v_worker;
 elsif v_type='documents' then update public.worker_profiles set documents_verified=(p_status='approved'),updated_at=now() where id=v_worker;
 elsif v_type='field' then update public.worker_profiles set field_verified=(p_status='approved'),field_verified_at=case when p_status='approved' then now() else null end,updated_at=now() where id=v_worker; end if;
 insert into public.admin_activity_logs(actor_user_id,action,target_type,target_id,details) values((select auth.uid()),'verification.'||p_status,'verification',p_verification_id::text,jsonb_build_object('worker_profile_id',v_worker,'verification_type',v_type,'notes',nullif(btrim(coalesce(p_notes,'')),'')));
 return jsonb_build_object('id',p_verification_id,'status',p_status);
end $$;

create or replace function public.admin_list_admins()
returns jsonb language plpgsql stable security definer set search_path=''
as $$
declare v_items jsonb;
begin
 if (select auth.uid()) is null or not public.admin_has_permission('admins.manage') then raise exception 'insufficient admin permission' using errcode='42501'; end if;
 select coalesce(jsonb_agg(jsonb_build_object(
 'user_id',m.user_id,'email',u.email,'is_active',m.is_active,'role_key',r.role_key,'role_name',r.name,'created_at',m.created_at,
 'overrides',coalesce((select jsonb_object_agg(mp.permission_key,mp.allowed) from public.admin_member_permissions mp where mp.user_id=m.user_id),'{}'::jsonb),
 'permissions',coalesce((select jsonb_object_agg(ap.permission_key,coalesce(mp.allowed,rp.permission_key is not null)) from public.admin_permissions ap left join public.admin_member_permissions mp on mp.user_id=m.user_id and mp.permission_key=ap.permission_key left join public.admin_role_permissions rp on rp.role_id=r.id and rp.permission_key=ap.permission_key),'{}'::jsonb)
 ) order by (r.role_key='owner') desc,u.email),'[]'::jsonb) into v_items
 from public.admin_members m join public.admin_roles r on r.id=m.role_id left join auth.users u on u.id=m.user_id;
 return jsonb_build_object('items',v_items,'total',jsonb_array_length(v_items));
end $$;

create or replace function public.admin_update_member(p_user_id uuid,p_role_key text,p_is_active boolean,p_permissions jsonb default '{}'::jsonb)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_role_id uuid; v_actor uuid;
begin
 v_actor := (select auth.uid());
 if v_actor is null or not public.admin_has_permission('admins.manage') then raise exception 'insufficient admin permission' using errcode='42501'; end if;
 if exists(select 1 from public.admin_members m join public.admin_roles r on r.id=m.role_id where m.user_id=p_user_id and r.role_key='owner') then raise exception 'owner account is protected' using errcode='42501'; end if;
 select id into v_role_id from public.admin_roles where role_key=p_role_key and role_key<>'owner';
 if v_role_id is null then raise exception 'invalid admin role' using errcode='22023'; end if;
 update public.admin_members set role_id=v_role_id,is_active=coalesce(p_is_active,false),updated_at=now() where user_id=p_user_id;
 if not found then raise exception 'admin member not found' using errcode='P0002'; end if;
 delete from public.admin_member_permissions where user_id=p_user_id;
 insert into public.admin_member_permissions(user_id,permission_key,allowed,updated_by)
 select p_user_id,key,value::text::boolean,v_actor from jsonb_each(coalesce(p_permissions,'{}'::jsonb))
 where exists(select 1 from public.admin_permissions ap where ap.permission_key=key);
 insert into public.admin_activity_logs(actor_user_id,action,target_type,target_id,details) values(v_actor,'admin.updated','admin_member',p_user_id::text,jsonb_build_object('role_key',p_role_key,'is_active',p_is_active,'permissions',p_permissions));
 return jsonb_build_object('user_id',p_user_id,'role_key',p_role_key,'is_active',p_is_active);
end $$;

revoke all on function public.admin_list_activity(integer,integer) from public;
revoke all on function public.admin_list_verifications(text,text,text) from public;
revoke all on function public.admin_review_verification(uuid,text,text) from public;
revoke all on function public.admin_list_admins() from public;
revoke all on function public.admin_update_member(uuid,text,boolean,jsonb) from public;
grant execute on function public.admin_list_activity(integer,integer) to authenticated;
grant execute on function public.admin_list_verifications(text,text,text) to authenticated;
grant execute on function public.admin_review_verification(uuid,text,text) to authenticated;
grant execute on function public.admin_list_admins() to authenticated;
grant execute on function public.admin_update_member(uuid,text,boolean,jsonb) to authenticated;

create or replace function public.admin_my_permissions()
returns jsonb language sql stable security definer set search_path=''
as $$
 select coalesce(jsonb_agg(ap.permission_key order by ap.permission_key),'[]'::jsonb)
 from public.admin_permissions ap
 where (select auth.uid()) is not null and public.admin_has_permission(ap.permission_key);
$$;

revoke all on function public.admin_my_permissions() from public;
revoke all on function public.admin_my_permissions() from anon;
grant execute on function public.admin_my_permissions() to authenticated;

-- These endpoints contain their own auth.uid() and permission checks.
revoke all on function public.admin_list_activity(integer,integer) from anon;
revoke all on function public.admin_list_verifications(text,text,text) from anon;
revoke all on function public.admin_review_verification(uuid,text,text) from anon;
revoke all on function public.admin_list_admins() from anon;
revoke all on function public.admin_update_member(uuid,text,boolean,jsonb) from anon;
revoke all on function public.admin_list_categories(text) from anon;
revoke all on function public.admin_save_category(uuid,text,uuid,boolean) from anon;
revoke all on function public.admin_list_projects(text,text,integer,integer) from anon;
revoke all on function public.admin_update_project_status(uuid,text) from anon;

create or replace function public.admin_remove_member(p_user_id uuid)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_actor uuid; v_email text;
begin
 v_actor := (select auth.uid());
 if v_actor is null or not public.admin_has_permission('admins.manage') then raise exception 'insufficient admin permission' using errcode='42501'; end if;
 if exists(select 1 from public.admin_members m join public.admin_roles r on r.id=m.role_id where m.user_id=p_user_id and r.role_key='owner') then raise exception 'owner account is protected' using errcode='42501'; end if;
 select email into v_email from auth.users where id=p_user_id;
 if not exists(select 1 from public.admin_members where user_id=p_user_id) then raise exception 'admin member not found' using errcode='P0002'; end if;
 insert into public.admin_activity_logs(actor_user_id,action,target_type,target_id,details) values(v_actor,'admin.removed','admin_member',p_user_id::text,jsonb_build_object('email',v_email));
 delete from public.admin_member_permissions where user_id=p_user_id;
 delete from public.admin_members where user_id=p_user_id;
 return jsonb_build_object('user_id',p_user_id,'removed',true);
end $$;
revoke all on function public.admin_remove_member(uuid) from public;
revoke all on function public.admin_remove_member(uuid) from anon;
grant execute on function public.admin_remove_member(uuid) to authenticated;
