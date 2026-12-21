
create table if not exists public.admin_roles (id uuid primary key default gen_random_uuid(), role_key text not null unique, name text not null, description text, is_system boolean not null default true, created_at timestamptz not null default now());
create table if not exists public.admin_permissions (permission_key text primary key, name text not null, description text);
create table if not exists public.admin_role_permissions (role_id uuid not null references public.admin_roles(id) on delete cascade, permission_key text not null references public.admin_permissions(permission_key) on delete cascade, primary key (role_id, permission_key));
create table if not exists public.admin_members (user_id uuid primary key references auth.users(id) on delete cascade, role_id uuid not null references public.admin_roles(id), is_active boolean not null default true, invited_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now());
create table if not exists public.admin_member_permissions (user_id uuid not null references public.admin_members(user_id) on delete cascade, permission_key text not null references public.admin_permissions(permission_key) on delete cascade, allowed boolean not null, updated_by uuid references auth.users(id) on delete set null, updated_at timestamptz not null default now(), primary key (user_id, permission_key));
create table if not exists public.admin_activity_logs (id bigint generated always as identity primary key, actor_user_id uuid references auth.users(id) on delete set null, action text not null, target_type text, target_id text, details jsonb not null default '{}'::jsonb, created_at timestamptz not null default now());
create index if not exists admin_activity_logs_created_at_idx on public.admin_activity_logs (created_at desc);
create index if not exists admin_activity_logs_actor_idx on public.admin_activity_logs (actor_user_id, created_at desc);

insert into public.admin_permissions (permission_key, name, description) values
('dashboard.view','مشاهده داشبورد','مشاهده آمار کلی پنل'),('users.view','مشاهده کاربران','مشاهده فهرست و جزئیات کاربران'),('users.manage','مدیریت کاربران','ویرایش یا مسدودسازی کاربران'),('workers.view','مشاهده استادکاران','مشاهده پروفایل استادکاران'),('workers.verify','بررسی استادکاران','بررسی و ثبت نتیجه مدارک و احرازها'),('projects.view','مشاهده پروژه‌ها','مشاهده پروژه‌ها و درخواست‌ها'),('projects.moderate','مدیریت پروژه‌ها','رسیدگی به محتوای پروژه‌ها'),('reviews.moderate','مدیریت نظرات','رسیدگی به نظرات و گزارش‌ها'),('catalog.manage','مدیریت دسته‌بندی و شهرها','مدیریت دسته‌ها، استان‌ها و شهرها'),('support.manage','مدیریت پشتیبانی','رسیدگی به پیام‌ها و شکایت‌ها'),('admins.manage','مدیریت مدیران','دعوت، تعلیق و تنظیم مجوز مدیران'),('audit.view','مشاهده گزارش فعالیت‌ها','مشاهده تاریخچه اقدامات مدیران')
on conflict (permission_key) do nothing;

insert into public.admin_roles (role_key, name, description) values
('owner','مالک اصلی','دسترسی کامل و غیرقابل واگذاری'),('super_admin','مدیر کل','مدیریت عملیات روزانه'),('user_operator','اپراتور کاربران','رسیدگی به حساب کاربران'),('worker_verifier','کارشناس تأیید استادکار','بررسی مدارک استادکاران'),('support_operator','اپراتور پشتیبانی','رسیدگی به درخواست‌ها و شکایت‌ها'),('content_moderator','ناظر محتوا','رسیدگی به پروژه‌ها و نظرات')
on conflict (role_key) do nothing;

insert into public.admin_role_permissions (role_id, permission_key)
select r.id, p.permission_key from public.admin_roles r cross join public.admin_permissions p where r.role_key = 'super_admin'
on conflict do nothing;

insert into public.admin_role_permissions (role_id, permission_key)
select r.id, x.permission_key from public.admin_roles r join (values
('user_operator','dashboard.view'),('user_operator','users.view'),('user_operator','users.manage'),
('worker_verifier','dashboard.view'),('worker_verifier','workers.view'),('worker_verifier','workers.verify'),
('support_operator','dashboard.view'),('support_operator','support.manage'),('support_operator','users.view'),
('content_moderator','dashboard.view'),('content_moderator','projects.view'),('content_moderator','projects.moderate'),('content_moderator','reviews.moderate')
) as x(role_key, permission_key) on x.role_key = r.role_key
on conflict do nothing;

create or replace function public.admin_has_permission(p_permission text)
returns boolean language sql stable security definer set search_path = ''
as $$
select exists (
 select 1 from public.admin_members m join public.admin_roles r on r.id=m.role_id
 where m.user_id=(select auth.uid()) and m.is_active=true
 and (r.role_key='owner' or coalesce(
  (select mp.allowed from public.admin_member_permissions mp where mp.user_id=m.user_id and mp.permission_key=p_permission),
  exists(select 1 from public.admin_role_permissions rp where rp.role_id=m.role_id and rp.permission_key=p_permission)
 ))
);
$$;

alter table public.admin_roles enable row level security;
alter table public.admin_permissions enable row level security;
alter table public.admin_role_permissions enable row level security;
alter table public.admin_members enable row level security;
alter table public.admin_member_permissions enable row level security;
alter table public.admin_activity_logs enable row level security;

create policy "admins can read own membership" on public.admin_members for select to authenticated using (user_id=(select auth.uid()) or public.admin_has_permission('admins.manage'));
create policy "owners manage admin members" on public.admin_members for all to authenticated using (public.admin_has_permission('admins.manage')) with check (public.admin_has_permission('admins.manage'));
create policy "admins manage roles" on public.admin_roles for all to authenticated using (public.admin_has_permission('admins.manage')) with check (public.admin_has_permission('admins.manage'));
create policy "admins read permissions" on public.admin_permissions for select to authenticated using (public.admin_has_permission('dashboard.view'));
create policy "admins manage role permissions" on public.admin_role_permissions for all to authenticated using (public.admin_has_permission('admins.manage')) with check (public.admin_has_permission('admins.manage'));
create policy "admins read own permission overrides" on public.admin_member_permissions for select to authenticated using (user_id=(select auth.uid()) or public.admin_has_permission('admins.manage'));
create policy "owners manage permission overrides" on public.admin_member_permissions for all to authenticated using (public.admin_has_permission('admins.manage')) with check (public.admin_has_permission('admins.manage'));
create policy "admins read activity logs" on public.admin_activity_logs for select to authenticated using (public.admin_has_permission('audit.view'));
create policy "admins insert activity logs" on public.admin_activity_logs for insert to authenticated with check (actor_user_id=(select auth.uid()) and public.admin_has_permission('dashboard.view'));

revoke all on function public.admin_has_permission(text) from public;
grant execute on function public.admin_has_permission(text) to authenticated;
