-- Drape · Phase 2: per-user monthly AI usage (scans / try-ons).
-- Written only by Edge Functions (service role); users may read their own.
-- Run this in Supabase → SQL Editor.

create table if not exists public.ai_usage (
  user_id uuid not null references auth.users(id) on delete cascade,
  period text not null,            -- 'YYYY-MM'
  scans int not null default 0,
  tryons int not null default 0,
  updated_at timestamptz not null default now(),
  primary key (user_id, period)
);

alter table public.ai_usage enable row level security;

-- Users can read their own usage (e.g. to show "2 scans left"); no client writes.
drop policy if exists "own usage read" on public.ai_usage;
create policy "own usage read" on public.ai_usage
  for select using (auth.uid() = user_id);
