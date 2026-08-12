alter table public.profiles
  add column cover_image_url text,
  add column accent_color text not null default 'transformative_teal',
  add constraint profiles_accent_color_check check (
    accent_color in (
      'dusty_rose', 'clay', 'transformative_teal',
      'fresh_purple', 'sage', 'cocoa_powder'
    )
  );

insert into storage.buckets (id, name, public)
values ('profile-media', 'profile-media', true)
on conflict (id) do update set public = true;

create policy "Users can upload their own profile media"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'profile-media'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
);

create policy "Users can update their own profile media"
on storage.objects for update to authenticated
using (
  bucket_id = 'profile-media'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
)
with check (
  bucket_id = 'profile-media'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
);

create policy "Users can delete their own profile media"
on storage.objects for delete to authenticated
using (
  bucket_id = 'profile-media'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
);

-- An accepted follower sees the same full private profile as other approved profile content.
create policy "Accepted followers can read private profiles"
on public.profiles for select to authenticated
using (
  account_visibility = 'private'
  and exists (
    select 1
    from public.relationships
    where follower_id = (select auth.uid())
      and followee_id = public.profiles.user_id
      and status = 'accepted'
  )
);

-- This function exposes only profile identity for a profile's accepted followers/followees.
-- Private profile lists are available only to their owner or an accepted follower.
create or replace function public.profile_relationships(
  profile_user_id uuid,
  relationship_kind text
)
returns table (
  user_id uuid,
  username text,
  display_name text,
  avatar_url text,
  account_visibility text
)
language sql
security definer
set search_path = public
stable
as $$
  select
    profile.user_id,
    profile.username,
    profile.display_name,
    profile.avatar_url,
    profile.account_visibility
  from public.relationships relationship
  join public.profiles profile
    on profile.user_id = case
      when relationship_kind = 'following' then relationship.followee_id
      when relationship_kind = 'followers' then relationship.follower_id
    end
  where relationship.status = 'accepted'
    and (
      (relationship_kind = 'following' and relationship.follower_id = profile_user_id)
      or (relationship_kind = 'followers' and relationship.followee_id = profile_user_id)
    )
    and (
      (select auth.uid()) = profile_user_id
      or exists (
        select 1 from public.profiles owner
        where owner.user_id = profile_user_id
          and owner.account_visibility = 'public'
      )
      or exists (
        select 1 from public.relationships access_relationship
        where access_relationship.follower_id = (select auth.uid())
          and access_relationship.followee_id = profile_user_id
          and access_relationship.status = 'accepted'
      )
    )
  order by relationship.created_at desc;
$$;

revoke all on function public.profile_relationships(uuid, text) from public;
grant execute on function public.profile_relationships(uuid, text) to authenticated;
