-- Daily Budget: cloud storage. Run once in Supabase > SQL Editor.
-- One row per login holds that person's whole budget. Row-level security
-- means each login can read and write only its own row.

create table if not exists public.budget_state (
  user_id    uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  data       jsonb not null,
  rev        bigint not null default 1,
  updated_at timestamptz not null default now()
);

alter table public.budget_state enable row level security;

drop policy if exists "read own row"   on public.budget_state;
drop policy if exists "insert own row" on public.budget_state;
drop policy if exists "update own row" on public.budget_state;

create policy "read own row"   on public.budget_state for select to authenticated using (auth.uid() = user_id);
create policy "insert own row" on public.budget_state for insert to authenticated with check (auth.uid() = user_id);
create policy "update own row" on public.budget_state for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Signed-out visitors get nothing. No delete from the app.
revoke all on public.budget_state from anon;
grant select, insert, update on public.budget_state to authenticated;
