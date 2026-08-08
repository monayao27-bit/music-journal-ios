create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  music_work_id uuid references public.music_works(id) on delete cascade not null,
  release_edition_id uuid references public.release_editions(id),
  rating_id uuid references public.ratings(id),
  title text not null,
  body text not null,
  visibility text not null default 'public',
  status text not null default 'draft',
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  published_at timestamptz,
  constraint review_visibility_check check (
    visibility in ('public', 'friends', 'private')
  ),
  constraint review_status_check check (
    status in ('draft', 'published')
  ),
  constraint review_title_length_check check (
    char_length(title) between 1 and 200
  ),
  constraint review_body_not_empty_check check (
    char_length(btrim(body)) > 0
  )
);

create index reviews_music_work_published_idx
  on public.reviews(music_work_id, published_at desc);
create index reviews_user_created_idx
  on public.reviews(user_id, created_at desc);

alter table public.reviews enable row level security;

grant select on public.reviews to anon, authenticated;
grant insert, update, delete on public.reviews to authenticated;

create policy "Public published reviews are readable"
on public.reviews for select to public
using (visibility = 'public' and status = 'published');

create policy "Users can read their own reviews"
on public.reviews for select to authenticated
using ((select auth.uid()) = user_id);

create policy "Users can insert their own reviews"
on public.reviews for insert to authenticated
with check ((select auth.uid()) = user_id);

create policy "Users can update their own reviews"
on public.reviews for update to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "Users can delete their own reviews"
on public.reviews for delete to authenticated
using ((select auth.uid()) = user_id);

create or replace function public.set_review_published_at()
returns trigger
language plpgsql
as $$
begin
  if new.status = 'published'
    and new.published_at is null
    and (tg_op = 'INSERT' or old.status is distinct from 'published') then
    new.published_at = now();
  end if;
  return new;
end;
$$;

create trigger set_review_published_at_before_write
before insert or update of status on public.reviews
for each row execute function public.set_review_published_at();
