-- Run this once in Supabase Dashboard > SQL Editor for project ardwxqhopuszmlboccbh.
create table if not exists public.homework_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  client_id text not null,
  due_date date not null,
  category text not null check (category in (
    '[성신] 3-1', '[성신] 영어', '[성신] 수학', '[청담] 영어',
    '[메타관] 수학', '[눈높이] 국어', '[눈높이] 사회', '[눈높이] 과학',
    '[클라세] 영어', '[클라세] 국어'
  )),
  source_text text not null,
  tasks jsonb not null default '[]'::jsonb check (jsonb_typeof(tasks) = 'array'),
  created_at timestamptz not null default now(),
  unique (user_id, client_id)
);

create index if not exists homework_entries_user_due_date_idx
  on public.homework_entries (user_id, due_date);

alter table public.homework_entries enable row level security;
revoke all on table public.homework_entries from anon;
grant select, insert, update, delete on table public.homework_entries to authenticated;

drop policy if exists "Users can read their own homework" on public.homework_entries;
create policy "Users can read their own homework"
  on public.homework_entries for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can add their own homework" on public.homework_entries;
create policy "Users can add their own homework"
  on public.homework_entries for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update their own homework" on public.homework_entries;
create policy "Users can update their own homework"
  on public.homework_entries for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can delete their own homework" on public.homework_entries;
create policy "Users can delete their own homework"
  on public.homework_entries for delete to authenticated
  using ((select auth.uid()) = user_id);
