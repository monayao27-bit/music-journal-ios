create table public.relationships (
  id uuid primary key default gen_random_uuid(),
  follower_id uuid references auth.users(id) on delete cascade not null,
  followee_id uuid references auth.users(id) on delete cascade not null,
  status text not null default 'accepted',
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  constraint relationship_status_check check (status in ('pending', 'accepted')),
  constraint relationship_not_self_check check (follower_id <> followee_id),
  constraint one_relationship_per_pair unique (follower_id, followee_id)
);

create index relationships_follower_status_idx
  on public.relationships(follower_id, status);
create index relationships_followee_status_idx
  on public.relationships(followee_id, status);

alter table public.relationships enable row level security;

grant select on public.relationships to authenticated;
grant insert, update, delete on public.relationships to authenticated;

create policy "Participants can read relationships"
on public.relationships for select to authenticated
using ((select auth.uid()) = follower_id or (select auth.uid()) = followee_id);

create policy "Users can follow other users"
on public.relationships for insert to authenticated
with check ((select auth.uid()) = follower_id);

create policy "Followees can accept pending requests"
on public.relationships for update to authenticated
using ((select auth.uid()) = followee_id)
with check ((select auth.uid()) = followee_id and status = 'accepted');

create policy "Participants can remove relationships"
on public.relationships for delete to authenticated
using ((select auth.uid()) = follower_id or (select auth.uid()) = followee_id);

-- Status comes from the followee's profile, never from a client-provided value.
create or replace function public.set_relationship_status()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  followee_visibility text;
begin
  select account_visibility into followee_visibility
  from public.profiles
  where user_id = new.followee_id;

  new.status = case
    when followee_visibility = 'private' then 'pending'
    else 'accepted'
  end;
  return new;
end;
$$;

create trigger set_relationship_status_before_insert
before insert on public.relationships
for each row execute function public.set_relationship_status();

create table public.likes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  log_id uuid references public.logs(id) on delete cascade,
  review_id uuid references public.reviews(id) on delete cascade,
  created_at timestamptz default now(),
  constraint like_exactly_one_target_check check (
    (log_id is not null and review_id is null)
    or (log_id is null and review_id is not null)
  )
);

create unique index likes_user_log_unique_idx
  on public.likes(user_id, log_id)
  where log_id is not null;
create unique index likes_user_review_unique_idx
  on public.likes(user_id, review_id)
  where review_id is not null;

alter table public.likes enable row level security;

grant select on public.likes to anon, authenticated;
grant insert, delete on public.likes to authenticated;

-- Counts are public; the app only renders likes for content already visible by RLS.
create policy "Likes are broadly readable"
on public.likes for select to public
using (true);

create policy "Users can create their own likes"
on public.likes for insert to authenticated
with check ((select auth.uid()) = user_id);

create policy "Users can delete their own likes"
on public.likes for delete to authenticated
using ((select auth.uid()) = user_id);
