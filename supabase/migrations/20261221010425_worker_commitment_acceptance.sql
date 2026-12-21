-- Explicit, versioned undertaking required before a user can register as a worker.
create table if not exists public.worker_commitments (
  user_id uuid not null references auth.users(id) on delete cascade,
  agreement_version text not null,
  accepted_at timestamptz not null default now(),
  primary key (user_id, agreement_version),
  constraint worker_commitments_current_version
    check (agreement_version = '2026-12-21-v1')
);

alter table public.worker_commitments enable row level security;

grant select, insert on public.worker_commitments to authenticated;

drop policy if exists "users read own worker commitments" on public.worker_commitments;
create policy "users read own worker commitments"
  on public.worker_commitments for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "users accept own current worker commitment" on public.worker_commitments;
create policy "users accept own current worker commitment"
  on public.worker_commitments for insert
  to authenticated
  with check (
    (select auth.uid()) = user_id
    and agreement_version = '2026-12-21-v1'
  );

-- Acceptance records are immutable from the client: no UPDATE or DELETE grants/policies.

create or replace function public.require_worker_commitment()
returns trigger
language plpgsql
set search_path = public
as $function$
begin
  if not exists (
    select 1
    from public.worker_commitments wc
    where wc.user_id = new.user_id
      and wc.agreement_version = '2026-12-21-v1'
  ) then
    raise exception 'Worker commitment acceptance is required before worker registration.'
      using errcode = '42501';
  end if;
  return new;
end;
$function$;

revoke execute on function public.require_worker_commitment() from public, anon, authenticated;

drop trigger if exists require_worker_commitment_before_worker_profile on public.worker_profiles;
create trigger require_worker_commitment_before_worker_profile
  before insert on public.worker_profiles
  for each row execute function public.require_worker_commitment();

drop trigger if exists require_worker_commitment_before_worker_role on public.user_roles;
create trigger require_worker_commitment_before_worker_role
  before insert on public.user_roles
  for each row
  when (new.role = 'worker')
  execute function public.require_worker_commitment();
