-- Row Level Security (RLS) policies

alter table public.users enable row level security;
alter table public.accounts enable row level security;
alter table public.categories enable row level security;
alter table public.transactions enable row level security;
alter table public.budgets enable row level security;

-- USERS
-- Allow the authenticated user to see/delete their own profile.
drop policy if exists users_select_own on public.users;
create policy users_select_own on public.users
  for select to authenticated
  using (id = auth.uid());

-- IMPORTANT: WITH CHECK (true) is required so the row can be created during sign-up.
drop policy if exists users_insert_any_authenticated on public.users;
create policy users_insert_any_authenticated on public.users
  for insert to authenticated
  with check (true);

-- IMPORTANT: WITH CHECK (true) required per Dreamflow guideline.
drop policy if exists users_update_own on public.users;
create policy users_update_own on public.users
  for update to authenticated
  using (id = auth.uid())
  with check (true);

drop policy if exists users_delete_own on public.users;
create policy users_delete_own on public.users
  for delete to authenticated
  using (id = auth.uid());

-- OTHER TABLES (MVP)
-- Allow any authenticated user to perform all operations.

drop policy if exists accounts_all_authenticated on public.accounts;
create policy accounts_all_authenticated on public.accounts
  for all to authenticated
  using (true)
  with check (true);

drop policy if exists categories_all_authenticated on public.categories;
create policy categories_all_authenticated on public.categories
  for all to authenticated
  using (true)
  with check (true);

drop policy if exists transactions_all_authenticated on public.transactions;
create policy transactions_all_authenticated on public.transactions
  for all to authenticated
  using (true)
  with check (true);

drop policy if exists budgets_all_authenticated on public.budgets;
create policy budgets_all_authenticated on public.budgets
  for all to authenticated
  using (true)
  with check (true);
