-- 5 Minutes Forward — Admin auth
-- Supabase Auth (email+password) handles login; admin_user is an explicit
-- allowlist mapping auth.users.id -> admin access, since not every
-- authenticated user should get CMS write access, just invited admins.

create table admin_user (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  created_at timestamptz not null default now()
);

alter table admin_user enable row level security;

-- Admins can see the admin list (so the CMS can show "who else has access"),
-- but only service_role can add/remove admins — done via SQL/dashboard for
-- now, not a self-service UI, since granting write access to the whole
-- platform is not something to expose behind a button yet.
create policy "admins can read admin_user"
  on admin_user for select
  to authenticated
  using (exists (select 1 from admin_user au where au.user_id = auth.uid()));

-- Helper used by every write policy below: is the current authenticated
-- user a listed admin?
create or replace function is_admin()
returns boolean
language sql
security definer
set search_path = ''
stable
as $$
  select exists (
    select 1 from public.admin_user where user_id = auth.uid()
  );
$$;

-- ─────────────────────────────────────────────
-- Write policies for authenticated admins.
-- Public policies from the earlier migration are untouched — this adds
-- admin write access alongside the existing public read/insert-only rules.
-- ─────────────────────────────────────────────

create policy "admins can write episodes"
  on episode for all
  to authenticated
  using (is_admin())
  with check (is_admin());

create policy "admins can write groupings"
  on grouping_entity for all
  to authenticated
  using (is_admin())
  with check (is_admin());

create policy "admins can write episode_grouping"
  on episode_grouping for all
  to authenticated
  using (is_admin())
  with check (is_admin());

create policy "admins can write topic"
  on topic for all
  to authenticated
  using (is_admin())
  with check (is_admin());

create policy "admins can write episode_topic"
  on episode_topic for all
  to authenticated
  using (is_admin())
  with check (is_admin());

create policy "admins can write site_settings"
  on site_settings for all
  to authenticated
  using (is_admin())
  with check (is_admin());

-- Admins get read access to feedback and the raw stats tables (public has
-- insert-only on feedback and zero access to stats — this is additive).
create policy "admins can read feedback"
  on feedback for select
  to authenticated
  using (is_admin());

create policy "admins can read episode_stats"
  on episode_stats for select
  to authenticated
  using (is_admin());

create policy "admins can read grouping_stats"
  on grouping_stats for select
  to authenticated
  using (is_admin());
