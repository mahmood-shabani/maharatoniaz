-- Require the current undertaking for both new and updated worker records/roles.
drop trigger if exists require_worker_commitment_before_worker_profile on public.worker_profiles;
create trigger require_worker_commitment_before_worker_profile
  before insert or update on public.worker_profiles
  for each row execute function public.require_worker_commitment();

drop trigger if exists require_worker_commitment_before_worker_role on public.user_roles;
create trigger require_worker_commitment_before_worker_role
  before insert or update on public.user_roles
  for each row
  when (new.role = 'worker')
  execute function public.require_worker_commitment();
