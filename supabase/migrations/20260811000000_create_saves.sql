create table public.saves (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  music_work_id uuid references public.music_works(id) on delete cascade not null,
  created_at timestamptz default now(),
  constraint one_save_per_user_work unique (user_id, music_work_id)
);

create index saves_user_created_at_idx on public.saves(user_id, created_at desc);

alter table public.saves enable row level security;

grant select, insert, delete on public.saves to authenticated;

create policy "Users can read their own saves"
on public.saves for select to authenticated
using ((select auth.uid()) = user_id);

create policy "Users can save their own music"
on public.saves for insert to authenticated
with check ((select auth.uid()) = user_id);

create policy "Users can remove their own saves"
on public.saves for delete to authenticated
using ((select auth.uid()) = user_id);
