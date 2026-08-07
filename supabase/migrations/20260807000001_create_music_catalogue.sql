create table public.artists (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  image_url text,
  external_ids jsonb not null default '{}',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table public.music_works (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  work_type text not null,
  primary_artist_id uuid references public.artists(id),
  artist_display_name text not null,
  release_date date,
  cover_art_url text,
  external_ids jsonb not null default '{}',
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  constraint music_work_type_check check (
    work_type in ('album', 'ep', 'track', 'single')
  )
);

create table public.release_editions (
  id uuid primary key default gen_random_uuid(),
  music_work_id uuid references public.music_works(id) on delete cascade not null,
  title text not null,
  edition_type text not null default 'original',
  release_date date,
  region text,
  label text,
  external_ids jsonb not null default '{}',
  approval_status text not null default 'approved',
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  constraint edition_type_check check (
    edition_type in (
      'original',
      'deluxe',
      'remaster',
      'reissue',
      'explicit',
      'clean',
      'regional',
      'other'
    )
  ),
  constraint approval_status_check check (
    approval_status in ('approved', 'pending', 'rejected')
  )
);

create table public.tracks (
  id uuid primary key default gen_random_uuid(),
  music_work_id uuid references public.music_works(id),
  release_edition_id uuid references public.release_editions(id) on delete cascade,
  title text not null,
  track_number int,
  duration_ms int,
  primary_artist_id uuid references public.artists(id),
  artist_display_name text not null,
  external_ids jsonb not null default '{}',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create index artists_spotify_external_id_idx
  on public.artists ((external_ids ->> 'spotify'));
create index music_works_spotify_external_id_idx
  on public.music_works ((external_ids ->> 'spotify'));

alter table public.artists enable row level security;
alter table public.music_works enable row level security;
alter table public.release_editions enable row level security;
alter table public.tracks enable row level security;

grant usage on schema public to anon, authenticated;
grant select on public.artists, public.music_works, public.release_editions, public.tracks to anon, authenticated;

-- The catalogue is shared, but only trusted Edge Functions using the service-role key
-- may mutate it. Never grant catalogue writes to anon or authenticated client roles.
revoke insert, update, delete on public.artists, public.music_works, public.release_editions, public.tracks from anon, authenticated;

create policy "Artists are publicly readable"
on public.artists for select to public using (true);

create policy "Music works are publicly readable"
on public.music_works for select to public using (true);

create policy "Release editions are publicly readable"
on public.release_editions for select to public using (true);

create policy "Tracks are publicly readable"
on public.tracks for select to public using (true);
