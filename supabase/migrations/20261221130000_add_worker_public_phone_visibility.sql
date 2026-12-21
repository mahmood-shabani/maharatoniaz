alter table public.worker_profiles
  add column if not exists show_phone boolean not null default false;

-- Phone numbers are exposed through the public directory only after an explicit
-- opt-in by the worker. The profiles table itself remains private to its owner.
create or replace view public.worker_directory
with (security_invoker = false)
as
select
  wp.user_id,
  p.display_name,
  wp.profession as headline,
  wp.bio,
  c.name as city,
  wp.category_id,
  wp.experience_years as years_experience,
  (wp.identity_verified or wp.documents_verified or wp.field_verified) as is_verified,
  wp.is_available,
  p.avatar_url,
  wp.created_at,
  coalesce(round(avg(r.rating)::numeric, 1), 0) as rating,
  count(r.id)::integer as review_count,
  case when wp.show_phone then p.phone else null end as phone
from public.worker_profiles wp
join public.profiles p on p.id = wp.user_id
join public.worker_cities wc on wc.worker_id = wp.id
join public.cities c on c.id = wc.city_id
left join public.reviews r on r.worker_id = wp.id
group by
  wp.id, wp.user_id, p.display_name, p.avatar_url, p.phone, wp.show_phone,
  wp.profession, wp.bio, c.name, wp.category_id, wp.experience_years,
  wp.identity_verified, wp.documents_verified, wp.field_verified,
  wp.is_available, wp.created_at;

grant select on public.worker_directory to anon, authenticated;
