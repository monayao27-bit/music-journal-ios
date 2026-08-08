-- Additive policies: existing public and owner policies remain unchanged.
create policy "Accepted followers can read friends ratings"
on public.ratings for select to authenticated
using (
  visibility = 'friends'
  and exists (
    select 1
    from public.relationships
    where follower_id = (select auth.uid())
      and followee_id = public.ratings.user_id
      and status = 'accepted'
  )
);

create policy "Accepted followers can read friends logs"
on public.logs for select to authenticated
using (
  visibility = 'friends'
  and status = 'published'
  and exists (
    select 1
    from public.relationships
    where follower_id = (select auth.uid())
      and followee_id = public.logs.user_id
      and status = 'accepted'
  )
);

create policy "Accepted followers can read friends reviews"
on public.reviews for select to authenticated
using (
  visibility = 'friends'
  and status = 'published'
  and exists (
    select 1
    from public.relationships
    where follower_id = (select auth.uid())
      and followee_id = public.reviews.user_id
      and status = 'accepted'
  )
);
