# Sound Column iOS

Native SwiftUI app for Sound Column, a social music journal. The project currently implements **Stage 6** from `SPEC.md`: following, pending private-profile requests, a basic feed, and likes alongside long reviews, ratings, listening logs, live Spotify-backed music search, authentication/basic profiles, the Stage 0 foundation, and a private Listen later shelf.

## Requirements

- Xcode 15 or newer
- iOS 17.0+ deployment target
- A Supabase project only if you want to initialise the client

## Open and run

1. Open `MusicJournal.xcodeproj` in Xcode.
2. Select the `MusicJournal` scheme and an iOS 17+ simulator.
3. Xcode resolves the Supabase package automatically; if needed, use **File → Packages → Resolve Package Versions**.
4. Run with Command-R.

The app opens to login, restores a persisted Supabase session on launch, routes users without a profile to onboarding, and shows a protected home/profile/search/settings tab experience after profile creation.

## Supabase configuration

The project reads `SUPABASE_URL` and `SUPABASE_ANON_KEY` from the generated app Info.plist. `Configuration/Supabase.xcconfig` contains blank committed defaults and optionally includes the ignored local override file.

For local development, create `Configuration/Supabase.local.xcconfig` with your project URL and Supabase anon/publishable key:

```xcconfig
SUPABASE_URL = https://your-project.supabase.co
SUPABASE_ANON_KEY = your-anon-or-publishable-key
```

Do not add service-role keys to an iOS app. `SupabaseClientProvider.makeClient()` validates this configuration and creates a client only when both values are present.

## Dependency

The Xcode project uses Swift Package Manager to resolve [supabase-swift](https://github.com/supabase/supabase-swift), exposing the `Supabase` product. No other dependencies are included. SwiftLint and SwiftFormat are intentionally deferred because the project has no established CI/linting workflow.

## Apply the database migrations

The Stage 1 profiles schema, Stage 2 shared catalogue schema, Stage 3 ratings/logs schema, Stage 4 reviews schema, Stage 5 saves schema, and Stage 6 relationships/likes/friends-visibility RLS policies live in `supabase/migrations/`. The latest migration also adds profile cover images, account accent colours, Storage policies, and profile relationship-list access.

With the Supabase CLI linked to your project, run:

```sh
supabase db push
```

Alternatively, review and run the migrations in the Supabase SQL Editor. The catalogue tables permit public reads only; no anon or authenticated role has write privileges. Ratings, logs, and reviews are owner-writable, with RLS exposing public published content to other users and friends-only content to accepted followers. Relationship status is assigned server-side from the followee profile's visibility.

## Spotify Edge Functions

Stage 2 uses `music-search` for live Spotify album/track results and `music-import` to create de-duplicated catalogue records. The iOS app never receives Spotify credentials.

Set the required Spotify secrets in your linked Supabase project:

~~~sh
supabase secrets set SPOTIFY_CLIENT_ID=your_spotify_client_id
supabase secrets set SPOTIFY_CLIENT_SECRET=your_spotify_client_secret
~~~

Deploy both functions:

~~~sh
supabase functions deploy music-search
supabase functions deploy music-import
~~~

`music-import` also uses Supabase-managed `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY` in the Edge Function runtime. Do not put the Spotify client ID, Spotify client secret, or Supabase service-role key in `Supabase.local.xcconfig`.

To test manually: run the migrations and deploy the functions, configure the app's URL and anon/publishable key, sign up or log in, complete a profile, then open **Search**. Search for an album or track, select it, then use **Rate or log** for an optional half-star rating and listening note, **Save to listen later** to add it to your private profile shelf, or **Write a review** to save a draft or publish long-form writing. Visit an available profile to follow it, then open **Home** to see followed users' visible activity and like it.

## Tests

Run all tests from Xcode with Command-U, or from Terminal:

```sh
xcodebuild test \
  -project MusicJournal.xcodeproj \
  -scheme MusicJournal \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

`MusicJournalTests` covers profile, rating/log, review, and like-target validation. `MusicJournalUITests` covers launch/navigation plus mock-backed rating accessibility, save, review, following, and feed flows without calling the network.

## Stage status

Completed: Stage 0 foundation, Stage 1 authentication/basic profiles, Stage 2 live Spotify catalogue search/import, Stage 3 ratings/logs, Stage 4 long reviews, the saves subset of Stage 5, and Stage 6 social v0. Profiles support avatar/cover images, profile relationship lists, and a six-colour accent preference. Custom lists and list items remain deferred.

Not implemented: custom lists/list items, comments, streaming playback/integrations, DJ mixes/recorded sets, or admin tools. These belong to later stages in `SPEC.md`.
