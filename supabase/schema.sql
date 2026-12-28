-- ACP initial schema draft. NOT APPLIED to any Supabase project.
-- Review and turn into a versioned migration only after a dedicated ACP project is selected.
-- No anon/authenticated table grants are made in this draft.

create extension if not exists pgcrypto;

create table if not exists public.tenants (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(name) between 1 and 160),
  slug text not null unique check (slug ~ '^[a-z0-9][a-z0-9-]{1,62}$'),
  status text not null default 'active' check (status in ('active', 'suspended', 'closed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.tenant_memberships (
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner', 'admin', 'operator', 'analyst')),
  created_at timestamptz not null default now(),
  primary key (tenant_id, user_id)
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  slug text not null,
  name text not null check (length(name) between 1 and 240),
  description text,
  category text,
  lifecycle_status text not null default 'draft'
    check (lifecycle_status in ('draft', 'review', 'published', 'paused', 'archived')),
  public_attributes jsonb not null default '{}'::jsonb check (jsonb_typeof(public_attributes) = 'object'),
  evidence jsonb not null default '[]'::jsonb check (jsonb_typeof(evidence) = 'array'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, slug)
);

create table if not exists public.supplier_offers (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  supplier_label text not null,
  supplier_reference text,
  unit_cost_minor bigint check (unit_cost_minor is null or unit_cost_minor >= 0),
  currency char(3) check (currency is null or currency ~ '^[A-Z]{3}$'),
  availability_status text not null default 'unknown'
    check (availability_status in ('unknown', 'unverified', 'available', 'limited', 'unavailable')),
  verification_status text not null default 'unverified'
    check (verification_status in ('unverified', 'pending', 'verified', 'rejected', 'stale')),
  evidence jsonb not null default '[]'::jsonb check (jsonb_typeof(evidence) = 'array'),
  observed_at timestamptz,
  expires_at timestamptz,
  private_terms jsonb not null default '{}'::jsonb check (jsonb_typeof(private_terms) = 'object'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.offer_requests (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  requester_type text not null check (requester_type in ('human', 'agent', 'operator')),
  requester_ref text,
  product_id uuid references public.products(id) on delete set null,
  query text not null check (length(query) between 1 and 4000),
  quantity integer not null check (quantity between 1 and 100000),
  destination_country char(2) not null check (destination_country ~ '^[A-Z]{2}$'),
  constraints jsonb not null default '{}'::jsonb check (jsonb_typeof(constraints) = 'object'),
  status text not null default 'received'
    check (status in ('received', 'queued', 'validating', 'researching', 'awaiting_supplier',
      'offer_ready', 'needs_human_review', 'rejected', 'expired', 'cancelled')),
  expires_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.jobs (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  job_type text not null check (length(job_type) between 1 and 120),
  schema_version integer not null default 1 check (schema_version > 0),
  payload jsonb not null default '{}'::jsonb check (jsonb_typeof(payload) = 'object'),
  status text not null default 'queued'
    check (status in ('queued', 'leased', 'retry_wait', 'succeeded', 'dead', 'cancelled')),
  attempts integer not null default 0 check (attempts >= 0),
  max_attempts integer not null default 5 check (max_attempts between 1 and 20),
  run_after timestamptz not null default now(),
  lease_owner text,
  lease_token uuid,
  lease_until timestamptz,
  idempotency_key text not null check (length(idempotency_key) between 1 and 200),
  last_error_code text,
  last_error_summary text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  started_at timestamptz,
  finished_at timestamptz,
  unique (tenant_id, job_type, idempotency_key)
);

create index if not exists jobs_ready_idx
  on public.jobs (status, run_after, created_at)
  where status in ('queued', 'retry_wait');
create index if not exists jobs_expired_lease_idx
  on public.jobs (lease_until) where status = 'leased';

create table if not exists public.audit_events (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  actor_type text not null check (actor_type in ('user', 'agent', 'worker', 'system')),
  actor_ref text,
  action text not null check (length(action) between 1 and 160),
  resource_type text not null check (length(resource_type) between 1 and 120),
  resource_id text,
  decision text,
  approval_ref text,
  correlation_id uuid,
  context_redacted jsonb not null default '{}'::jsonb check (jsonb_typeof(context_redacted) = 'object'),
  created_at timestamptz not null default now()
);
create index if not exists audit_events_tenant_time_idx
  on public.audit_events (tenant_id, created_at desc);

alter table public.tenants enable row level security;
alter table public.tenant_memberships enable row level security;
alter table public.products enable row level security;
alter table public.supplier_offers enable row level security;
alter table public.offer_requests enable row level security;
alter table public.jobs enable row level security;
alter table public.audit_events enable row level security;

create policy "memberships_select_self"
  on public.tenant_memberships for select to authenticated
  using (user_id = (select auth.uid()));

create policy "tenants_select_member"
  on public.tenants for select to authenticated
  using (exists (
    select 1 from public.tenant_memberships m
    where m.tenant_id = tenants.id and m.user_id = (select auth.uid())
  ));

create policy "products_select_member"
  on public.products for select to authenticated
  using (exists (
    select 1 from public.tenant_memberships m
    where m.tenant_id = products.tenant_id and m.user_id = (select auth.uid())
  ));

-- Supplier offers, requests, jobs, and audit events are server-only by default.
-- Add narrowly scoped policies only when a concrete user workflow requires them.
