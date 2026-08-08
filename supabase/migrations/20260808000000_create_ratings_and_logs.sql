create table public.ratings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  music_work_id uuid references public.music_works(id) on delete cascade not null,
  release_edition_id uuid references public.release_editions(id),
  value numeric,
  visibility text not null default 'public',
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  constraint one_rating_per_user_work unique (user_id, music_work_id),
  constraint rating_value_check check (
    value is null or value in (0.5, 1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5)
  ),
  constraint rating_visibility_check check (
    visibility in ('public', 'friends', 'private')
  )
);

create table public.rating_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  music_work_id uuid references public.music_works(id) on delete cascade not null,
  old_value numeric,
  new_value numeric,
  changed_at timestamptz default now()
);

create table public.logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  music_work_id uuid references public.music_works(id) on delete cascade not null,
  release_edition_id uuid references public.release_editions(id),
  rating_id uuid references public.ratings(id),
  short_comment text,
  listened_at timestamptz,
  visibility text not null default 'public',
  status text not null default 'published',
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  constraint short_comment_length_check check (
    char_length(coalesce(short_comment, '')) <= 500
  ),
  constraint log_visibility_check check (
    visibility in ('public', 'friends', 'private')
  ),
  constraint log_status_check check (
    status in ('draft', 'published')
  )
);

create index ratings_user_music_work_idx on public.ratings(user_id, music_work_id);
create index logs_music_work_idx on public.logs(music_work_id, created_at desc);
create index logs_user_idx on public.logs(user_id, created_at desc);

alter table public.ratings enable row level security;
alter table public.rating_history enable row level security;
alter table public.logs enable row level security;

grant select on public.ratings, public.rating_history, public.logs to anon, authenticated;
grant insert, update, delete on public.ratings, public.logs to authenticated;

create policy "Public ratings are readable"
on public.ratings for select to public
using (visibility = 'public');

create policy "Users can read their own ratings"
on public.ratings for select to authenticated
using ((select auth.uid()) = user_id);

create policy "Users can insert their own ratings"
on public.ratings for insert to authenticated
with check ((select auth.uid()) = user_id);

create policy "Users can update their own ratings"
on public.ratings for update to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "Users can delete their own ratings"
on public.ratings for delete to authenticated
using ((select auth.uid()) = user_id);

create policy "Users can read their own rating history"
on public.rating_history for select to authenticated
using ((select auth.uid()) = user_id);

create policy "Public published logs are readable"
on public.logs for select to public
using (visibility = 'public' and status = 'published');

create policy "Users can read their own logs"
on public.logs for select to authenticated
using ((select auth.uid()) = user_id);

create policy "Users can insert their own logs"
on public.logs for insert to authenticated
with check ((select auth.uid()) = user_id);

create policy "Users can update their own logs"
on public.logs for update to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "Users can delete their own logs"
on public.logs for delete to authenticated
using ((select auth.uid()) = user_id);

-- Runs as the migration owner so audit rows remain append-only to clients.
create or replace function public.record_rating_history()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'INSERT' and new.value is not null then
    insert into public.rating_history (user_id, music_work_id, old_value, new_value)
    values (new.user_id, new.music_work_id, null, new.value);
  elsif tg_op = 'UPDATE' and new.value is distinct from old.value then
    insert into public.rating_history (user_id, music_work_id, old_value, new_value)
    values (new.user_id, new.music_work_id, old.value, new.value);
  end if;
  return new;
end;
$$;

create trigger record_rating_history_after_change
after insert or update of value on public.ratings
for each row execute function public.record_rating_history();
