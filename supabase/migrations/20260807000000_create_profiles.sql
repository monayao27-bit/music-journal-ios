create table public.profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade unique not null,
  username text unique not null,
  display_name text not null,
  avatar_url text,
  bio text,
  account_visibility text not null default 'public',
  default_rating_visibility text not null default 'public',
  show_stats boolean not null default true,
  show_recent_activity boolean not null default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  constraint profiles_username_format check (
    username ~ '^[a-z0-9_](?:[a-z0-9_.]{1,22}[a-z0-9_])?$'
    and username !~ '\.\.'
  ),
  constraint profiles_account_visibility_check check (
    account_visibility in ('public', 'private')
  ),
  constraint profiles_default_rating_visibility_check check (
    default_rating_visibility in ('public', 'friends', 'private')
  ),
  constraint profiles_bio_length_check check (
    char_length(coalesce(bio, '')) <= 160
  )
);

create index profiles_username_idx on public.profiles(username);
create index profiles_user_id_idx on public.profiles(user_id);

alter table public.profiles enable row level security;

grant usage on schema public to anon, authenticated;
grant select on public.profiles to anon, authenticated;
grant insert, update on public.profiles to authenticated;

create policy "Public profiles are readable"
on public.profiles for select
to public
using (account_visibility = 'public');

create policy "Users can read their own profile"
on public.profiles for select
to authenticated
using ((select auth.uid()) = user_id);

create policy "Users can insert their own profile"
on public.profiles for insert
to authenticated
with check ((select auth.uid()) = user_id);

create policy "Users can update their own profile"
on public.profiles for update
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);
