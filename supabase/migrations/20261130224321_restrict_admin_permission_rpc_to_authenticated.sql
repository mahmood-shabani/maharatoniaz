revoke all on function public.admin_has_permission(text) from public;
revoke all on function public.admin_has_permission(text) from anon;
grant execute on function public.admin_has_permission(text) to authenticated;