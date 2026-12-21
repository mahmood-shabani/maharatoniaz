-- Restrict client writes to user-editable fields only.
-- Verification and moderation state must only be changed by trusted admin RPCs.

-- Profiles: users may edit their public profile, but not role flags or legal audit fields.
revoke insert, update, delete on table public.profiles from authenticated;
grant insert (id, display_name, selected_city_id, avatar_url)
  on table public.profiles to authenticated;
grant update (id, display_name, selected_city_id, avatar_url)
  on table public.profiles to authenticated;

-- Worker profiles: prevent self-approval and tampering with admin moderation state.
revoke insert, update, delete on table public.worker_profiles from authenticated;
revoke select on table public.worker_profiles from anon, authenticated;
revoke select (admin_disabled_at, admin_status_reason)
  on table public.worker_profiles from anon, authenticated;

grant select (
  id, user_id, profession, bio, experience_years, base_price,
  identity_verified, documents_verified, field_verified, field_verified_at,
  created_at, updated_at, category_id, is_available
) on table public.worker_profiles to anon, authenticated;

grant insert (user_id, profession, bio, experience_years, category_id)
  on table public.worker_profiles to authenticated;
grant update (user_id, profession, bio, experience_years, category_id)
  on table public.worker_profiles to authenticated;

-- Projects: clients may create requests, but cannot rewrite workflow status or delete requests directly.
revoke insert, update, delete on table public.projects from authenticated;
grant insert (
  customer_id, city_id, title, description, budget_min, budget_max,
  category_id, target_worker_id
) on table public.projects to authenticated;

-- Reviews: users may submit content, but cannot set moderation metadata or edit/delete published reviews.
revoke insert, update, delete on table public.reviews from authenticated;
revoke select on table public.reviews from authenticated;
grant select (
  id, project_id, worker_id, customer_id, rating, comment, created_at, is_visible
) on table public.reviews to authenticated;
grant insert (project_id, worker_id, customer_id, rating, comment)
  on table public.reviews to authenticated;
