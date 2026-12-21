create or replace function public.admin_dashboard_stats()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  stats jsonb;
begin
  if (select auth.uid()) is null
     or not public.admin_has_permission('dashboard.view') then
    raise exception 'insufficient admin permission'
      using errcode = '42501';
  end if;

  select jsonb_build_object(
    'users', (select count(*) from public.profiles),
    'workers', (select count(*) from public.worker_profiles),
    'projects', (select count(*) from public.projects),
    'pending_verifications', (
      select count(*) from public.verifications where status = 'pending'
    ),
    'categories', (
      select count(*) from public.categories where is_active = true
    )
  )
  into stats;

  return stats;
end;
$$;

revoke all on function public.admin_dashboard_stats() from public;
revoke all on function public.admin_dashboard_stats() from anon;
grant execute on function public.admin_dashboard_stats() to authenticated;