-- Search exposes only minimal identity for discoverability. The underlying
-- profiles table keeps its existing RLS policies for all private profile data.
create view public.profile_search_results
with (security_invoker = false) as
select
  user_id,
  username,
  display_name,
  avatar_url,
  account_visibility
from public.profiles;

-- Views run with the view owner's privileges by default, so this constrained
-- projection can be searched by signed-in users without exposing table columns
-- or relaxing RLS on public.profiles itself.
revoke all on public.profile_search_results from public, anon;
grant select on public.profile_search_results to authenticated;
