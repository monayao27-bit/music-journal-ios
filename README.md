# Music Journal iOS

Native SwiftUI app for a social music journal. The project currently implements **Stage 1** from `SPEC.md`: Supabase email/password authentication, persisted session routing, basic profiles, and the Stage 0 foundation.

## Requirements

- Xcode 15 or newer
- iOS 17.0+ deployment target
- A Supabase project only if you want to initialise the client

## Open and run

1. Open `MusicJournal.xcodeproj` in Xcode.
2. Select the `MusicJournal` scheme and an iOS 17+ simulator.
3. Xcode resolves the Supabase package automatically; if needed, use **File → Packages → Resolve Package Versions**.
4. Run with Command-R.

The app opens to login, restores a persisted Supabase session on launch, routes users without a profile to onboarding, and shows a protected home/profile/settings tab experience after profile creation.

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

## Apply the database migration

The Stage 1 profiles schema and RLS policies live in `supabase/migrations/20260807000000_create_profiles.sql`.

With the Supabase CLI linked to your project, run:

```sh
supabase db push
```

Alternatively, review and run the migration in the Supabase SQL Editor. The migration creates the `profiles` table, its constraints and indexes, enables RLS, and permits users to create and update only their own profile while allowing public-profile reads.

## Tests

Run all tests from Xcode with Command-U, or from Terminal:

```sh
xcodebuild test \
  -project MusicJournal.xcodeproj \
  -scheme MusicJournal \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

`MusicJournalTests` contains an XCTest unit smoke test. `MusicJournalUITests` verifies that the app launches and renders its tab bar.

## Stage status

Completed: Stage 0 foundation and Stage 1 authentication/basic profiles.

Not implemented: music catalogue/search, ratings, listening logs, reviews, lists, social features, or external music integrations. These belong to later stages in `SPEC.md`.
