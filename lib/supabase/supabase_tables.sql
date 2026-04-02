-- Supabase schema for Akıllı Bütçe Takibim (Budget Tracker)
--
-- Notes
-- - All primary keys are UUID.
-- - Column naming is snake_case to match Postgres conventions.
-- - App models use camelCase; mapping is handled in SupabaseAppDatabase.

-- Required for gen_random_uuid()
create extension if not exists "pgcrypto";

-- User profile table (linked to auth.users)
create table if not exists public.users (
  id uuid primary key references auth.users (id) on delete cascade,
  email text,
  full_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.accounts (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  type text not null check (type in ('cash', 'bank', 'creditCard')),
  initial_balance numeric(14,2) not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  icon_key text not null,
  color_value int not null,
  is_default boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  type text not null check (type in ('income', 'expense', 'transfer')),
  amount numeric(14,2) not null,
  date timestamptz not null,
  category_id uuid references public.categories (id) on delete set null,
  account_id uuid not null references public.accounts (id) on delete restrict,
  to_account_id uuid references public.accounts (id) on delete set null,
  note text,
  tags text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.budgets (
  id uuid primary key default gen_random_uuid(),
  month text not null, -- YYYY-MM
  category_id uuid references public.categories (id) on delete set null,
  limit_amount numeric(14,2) not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Helpful indexes
create index if not exists idx_transactions_date on public.transactions (date desc);
create index if not exists idx_transactions_account_id on public.transactions (account_id);
create index if not exists idx_transactions_category_id on public.transactions (category_id);
create unique index if not exists idx_budgets_month_category_unique on public.budgets (month, category_id);
