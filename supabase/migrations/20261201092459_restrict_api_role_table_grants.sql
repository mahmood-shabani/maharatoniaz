
-- Remove broad default grants. RLS remains the row-level boundary for signed-in users.
revoke all privileges on all tables in schema public from anon, authenticated;

-- Signed-in app operations keep ordinary CRUD rights; RLS decides which rows/actions are allowed.
grant select, insert, update, delete on table
  public.admin_activity_logs, public.admin_member_permissions, public.admin_members,
  public.admin_permissions, public.admin_role_permissions, public.admin_roles,
  public.categories, public.cities, public.profiles, public.projects, public.proposals,
  public.provinces, public.reviews, public.services, public.user_roles,
  public.verifications, public.worker_cities, public.worker_profiles,
  public.worker_public_profiles, public.worker_services
to authenticated;

-- No TRUNCATE, REFERENCES, or TRIGGER privileges for API roles.
grant usage, select on all sequences in schema public to authenticated;

-- Anonymous clients receive read-only access only to public catalog/directory data.
grant select on table public.categories, public.cities, public.provinces,
  public.worker_directory, public.worker_public_profiles
to anon;

-- worker_directory is security_invoker=true, so grant only the underlying columns
-- actually needed by the public directory view. Existing RLS policies still apply.
grant select (id, user_id, profession, bio, category_id, experience_years,
              identity_verified, documents_verified, field_verified,
              is_available, created_at)
on public.worker_profiles to anon;

grant select (worker_id, city_id) on public.worker_cities to anon;
grant select (id, name) on public.cities to anon;
grant select (id, worker_id, rating) on public.reviews to anon;

-- The view itself remains available only as SELECT.
grant select on public.worker_directory to anon, authenticated;
