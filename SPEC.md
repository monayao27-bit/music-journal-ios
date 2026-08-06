# iOS App Technical Spec: Social Music Journal

## 0. Purpose

Build a native iOS app for a social music journal.

The app lets users:

* Create a personal music profile.
* Search for music.
* Rate albums, EPs, tracks, and singles.
* Log listens.
* Write short comments.
* Later write long reviews and essays.
* Save music to listen later.
* Build a taste-led profile.
* Eventually discover music through friends, taste-neighbours, critics, and curated content.

The first build should be iOS-first, not web-first.
Core product loop:

```txt
Find music → rate/log/review → publish to profile → discover through people
```

This spec is intended for Claude, Cursor, and Codex-assisted development. Keep implementation staged. Do not attempt the full MVP in one pass.

## 1. Product Principles

### 1.1 What the app is

A refined, indie, minimalist music journal for growing personal taste.
The app should feel closer to:

* Letterboxd's logging behaviour
* Substack's long-form writing energy
* MUBI's tasteful visual restraint
* Pitchfork's cultural context

But it should not feel like a RateYourMusic clone.

### 1.2 What matters most

Prioritise:

1. Beautiful logging/rating UX.
2. Personal profile identity.
3. Music search and catalogue quality.
4. Short comments first.
5. Long reviews later.
6. Social discovery after the core loop works.

### 1.3 What not to build early

Do not build early:

* Web app
* Android app
* Direct messages
* In-app full music playback
* Artist ratings
* Artist/label dashboards
* Paid promotion
* Complex charts
* Full recommendation engine
* Full Discogs-level metadata system
* DJ sets/music videos/mash-ups
* Verified critics/artists
* Subscriptions/payments

## 2. Recommended Stack

### 2.1 iOS app

Use:

* Swift
* SwiftUI
* Swift Concurrency: `async/await`
* Observation framework where appropriate
* MVVM or lightweight feature-based architecture
* Swift Package Manager
* XCTest
* XCUITest

Recommended iOS target:

```txt
iOS 17+
```

This keeps development modern while avoiding too much backwards compatibility complexity.

### 2.2 Backend/platform

Use:

* Supabase Auth
* Supabase Postgres
* Supabase Row Level Security
* Supabase Storage
* Supabase Edge Functions
* Supabase Swift client

### 2.3 Music data

Use a backend-mediated metadata layer.
Possible sources:

* Spotify API
* Last.fm API
* MusicBrainz later if better open metadata is needed

Important:

* Do not call secret-bearing Spotify flows directly from the iOS app.
* Use Supabase Edge Functions for metadata search, normalisation, caching, and API key protection.
* The iOS app should call internal Supabase functions/endpoints, not expose provider secrets.

### 2.4 Suggested Swift packages

Use only when needed:

```txt
supabase-swift
NukeUI or Kingfisher for image loading/caching
SwiftLint
SwiftFormat
```

Avoid unnecessary dependencies.
Do not introduce a large architecture framework unless clearly justified.

## 3. High-Level Architecture

### 3.1 App architecture

Use feature-based organisation.
Suggested structure:

```txt
MusicJournal/
  App/
    MusicJournalApp.swift
    AppRouter.swift
    AppEnvironment.swift

  Core/
    Supabase/
      SupabaseClientProvider.swift
      AuthSessionManager.swift
    Networking/
      APIClient.swift
      APIError.swift
    Models/
      Profile.swift
      Artist.swift
      MusicWork.swift
      Rating.swift
      Log.swift
    Validation/
      ProfileValidation.swift
    DesignSystem/
      MJButton.swift
      MJTextField.swift
      MJCard.swift
      MJAvatar.swift
      MJEmptyState.swift
      MJRatingView.swift
    Utilities/
      DateFormatting.swift
      Constants.swift

  Features/
    Auth/
      LoginView.swift
      SignupView.swift
      AuthViewModel.swift

    Onboarding/
      OnboardingProfileView.swift
      OnboardingViewModel.swift

    Home/
      HomeView.swift
      HomeViewModel.swift

    Profile/
      ProfileView.swift
      EditProfileView.swift
      ProfileViewModel.swift
      EditProfileViewModel.swift

    MusicSearch/
      MusicSearchView.swift
      MusicSearchViewModel.swift
      MusicSearchResultRow.swift

    MusicDetail/
      MusicDetailView.swift
      MusicDetailViewModel.swift

    Logging/
      LogMusicView.swift
      RatingInputView.swift
      LogMusicViewModel.swift

    Settings/
      SettingsView.swift
      PrivacySettingsView.swift

  Services/
    AuthService.swift
    ProfileService.swift
    MusicCatalogueService.swift
    RatingService.swift
    LogService.swift
    ImageUploadService.swift

  Tests/
```

Keep files small and readable.

### 3.2 Data flow

Preferred flow:

```txt
SwiftUI View
→ ViewModel
→ Service
→ Supabase client / Edge Function
→ Supabase Postgres / external music API
```

Rules:

* Views should not contain database logic.
* ViewModels handle UI state.
* Services handle network/database operations.
* Validation should be shared and testable.
* Error states must be surfaced clearly.

## 4. Supabase Backend Design

### 4.1 Tables required for early stages

Stage 0–1 requires:

* `profiles`

Stage 2 requires:

* `artists`
* `music_works`
* `release_editions`
* `tracks`

Stage 3 requires:

* `ratings`
* `rating_history`
* `logs`

Later stages require:

* `reviews`
* `lists`
* `list_items`
* `saves`
* `relationships`
* `likes`
* `comments`
* `catalogue_submissions`
* `reports`

Do not create all UI for these tables immediately. It is acceptable to define the schema early if useful, but implementation should remain staged.

## 5. Database Schema

### 5.1 profiles

```sql
create table profiles (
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

  constraint username_format check (
    username ~ '^[a-z0-9_](?:[a-z0-9_.]{1,22}[a-z0-9_])?$'
    and username not like '%.%'
  ),

  constraint account_visibility_check check (
    account_visibility in ('public', 'private')
  ),

  constraint default_rating_visibility_check check (
    default_rating_visibility in ('public', 'friends', 'private')
  ),

  constraint bio_length_check check (
    char_length(coalesce(bio, '')) <= 160
  )
);
```

Note: the username regex should also prevent consecutive dots in application validation.

Indexes:

```sql
create index profiles_username_idx on profiles(username);
create index profiles_user_id_idx on profiles(user_id);
```

### 5.2 artists

```sql
create table artists (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  image_url text,
  external_ids jsonb not null default '{}',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
```

Artists are catalogue entities only. Users cannot rate artists.

### 5.3 music_works

```sql
create table music_works (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  work_type text not null,
  primary_artist_id uuid references artists(id),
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
```

### 5.4 release_editions

```sql
create table release_editions (
  id uuid primary key default gen_random_uuid(),
  music_work_id uuid references music_works(id) on delete cascade not null,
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
```

### 5.5 tracks

```sql
create table tracks (
  id uuid primary key default gen_random_uuid(),
  music_work_id uuid references music_works(id),
  release_edition_id uuid references release_editions(id) on delete cascade,
  title text not null,
  track_number int,
  duration_ms int,
  primary_artist_id uuid references artists(id),
  artist_display_name text not null,
  external_ids jsonb not null default '{}',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
```

### 5.6 ratings

```sql
create table ratings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  music_work_id uuid references music_works(id) on delete cascade not null,
  release_edition_id uuid references release_editions(id),
  value numeric,
  visibility text not null default 'public',
  created_at timestamptz default now(),
  updated_at timestamptz default now(),

  constraint one_rating_per_user_work unique (user_id, music_work_id),

  constraint rating_value_check check (
    value is null or value in (0.5,1,1.5,2,2.5,3,3.5,4,4.5,5)
  ),

  constraint rating_visibility_check check (
    visibility in ('public', 'friends', 'private')
  )
);
```

### 5.7 rating_history

```sql
create table rating_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  music_work_id uuid references music_works(id) on delete cascade not null,
  old_value numeric,
  new_value numeric,
  changed_at timestamptz default now()
);
```

### 5.8 logs

```sql
create table logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  music_work_id uuid references music_works(id) on delete cascade not null,
  release_edition_id uuid references release_editions(id),
  rating_id uuid references ratings(id),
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
```

## 6. Row-Level Security

RLS is mandatory.

### 6.1 General rules

* Users can read public published content.
* Users can read their own private/draft content.
* Users can insert/update/delete only their own content.
* Private/friends-only logic must be enforced server-side.
* Admin/service operations should use Supabase Edge Functions or service role, never client-side service role keys.

### 6.2 profiles RLS

Required policies:

* Public profiles readable by all.
* Authenticated users can read their own profile.
* Authenticated users can insert their own profile.
* Authenticated users can update only their own profile.
* Authenticated users cannot update another profile.

### 6.3 Later content RLS

When ratings/logs are added:

* Public published logs readable by all.
* Private logs readable only by owner.
* Friends-only logs readable only by approved friends later.
* Draft logs readable only by owner.
* Ratings follow the same visibility rules.

## 7. Supabase Edge Functions

Use Edge Functions for external music metadata.

### 7.1 Required functions later

`music-search`

Purpose:

* Accept query from iOS app.
* Search internal catalogue first if desired.
* Search Spotify and/or Last.fm.
* Normalise results.
* Return lightweight result cards.
* Do not expose external API secrets to iOS.

Input:

```json
{
  "query": "blonde frank ocean",
  "limit": 20,
  "types": ["album", "track"]
}
```

Output:

```json
{
  "results": [
    {
      "source": "spotify",
      "external_id": "string",
      "title": "Blonde",
      "artist_display_name": "Frank Ocean",
      "work_type": "album",
      "release_date": "2016-08-20",
      "cover_art_url": "https://...",
      "confidence": 0.98
    }
  ]
}
```

`music-import`

Purpose:

* Import selected metadata result into internal catalogue.
* De-duplicate against existing `music_works`.
* Create artist, music work, edition, and tracks where available.

Input:

```json
{
  "source": "spotify",
  "external_id": "string",
  "work_type": "album"
}
```

Output:

```json
{
  "music_work_id": "uuid",
  "created": true,
  "matched_existing": false
}
```

### 7.2 API provider guidance

Use Spotify when:

* Search UX quality matters.
* Cover art quality matters.
* Streaming links matter.

Use Last.fm when:

* You want broader listening-cultural metadata.
* Tags and scrobble-style data become useful.
* You want an additional fallback.

Possible later addition:

* MusicBrainz for more open catalogue identity and deduplication.

## 8. iOS Authentication

### 8.1 MVP auth methods

Use Supabase Auth.
Start with:

* Email/password
* Later: Sign in with Apple

### 8.2 Required auth flows

Implement:

* Sign up
* Log in
* Log out
* Session persistence
* Session refresh
* Profile creation after signup
* Redirect signed-in user to home/profile
* Redirect signed-out user to login

### 8.3 Session state

Create:

```swift
AuthSessionManager
```

Responsibilities:

* Observe Supabase auth state.
* Expose current session.
* Expose current user id.
* Handle sign in.
* Handle sign out.
* Handle sign up.
* Load current profile.
* Determine app route:
   * signed out
   * signed in without profile
   * signed in with profile

Possible app states:

```swift
enum AppAuthState {
    case loading
    case signedOut
    case signedInNeedsProfile
    case signedIn(Profile)
}
```

## 9. iOS Models

Use Swift structs conforming to:

```swift
Codable
Identifiable
Equatable
Sendable where practical
```

### 9.1 Profile

```swift
struct Profile: Codable, Identifiable, Equatable {
    let id: UUID
    let userId: UUID
    var username: String
    var displayName: String
    var avatarUrl: URL?
    var bio: String?
    var accountVisibility: AccountVisibility
    var defaultRatingVisibility: ContentVisibility
    var showStats: Bool
    var showRecentActivity: Bool
    let createdAt: Date?
    let updatedAt: Date?
}
```

### 9.2 Enums

```swift
enum AccountVisibility: String, Codable, CaseIterable {
    case `public`
    case `private`
}

enum ContentVisibility: String, Codable, CaseIterable {
    case `public`
    case friends
    case `private`
}

enum MusicWorkType: String, Codable, CaseIterable {
    case album
    case ep
    case track
    case single
}

enum LogStatus: String, Codable, CaseIterable {
    case draft
    case published
}
```

### 9.3 MusicWork

```swift
struct MusicWork: Codable, Identifiable, Equatable {
    let id: UUID
    var title: String
    var workType: MusicWorkType
    var primaryArtistId: UUID?
    var artistDisplayName: String
    var releaseDate: Date?
    var coverArtUrl: URL?
    var externalIds: [String: String]
    let createdAt: Date?
    let updatedAt: Date?
}
```

### 9.4 Rating

```swift
struct Rating: Codable, Identifiable, Equatable {
    let id: UUID
    let userId: UUID
    let musicWorkId: UUID
    let releaseEditionId: UUID?
    var value: Double?
    var visibility: ContentVisibility
    let createdAt: Date?
    let updatedAt: Date?
}
```

### 9.5 Log

```swift
struct Log: Codable, Identifiable, Equatable {
    let id: UUID
    let userId: UUID
    let musicWorkId: UUID
    let releaseEditionId: UUID?
    let ratingId: UUID?
    var shortComment: String?
    var listenedAt: Date?
    var visibility: ContentVisibility
    var status: LogStatus
    let createdAt: Date?
    let updatedAt: Date?
}
```

## 10. Validation Rules

Validation must run client-side and server-side.

### 10.1 Username

Rules:

* Required
* Lower-case
* 3–24 characters
* Allowed characters:
   * `a-z`
   * `0-9`
   * `_`
   * `.`
* Cannot start with `.`
* Cannot end with `.`
* Cannot contain consecutive `..`

### 10.2 Display name

Rules:

* Required
* 1–50 characters

### 10.3 Bio

Rules:

* Optional
* Max 160 characters

### 10.4 Rating

Rules:

* Optional
* If present, must be:
   * 0.5
   * 1.0
   * 1.5
   * 2.0
   * 2.5
   * 3.0
   * 3.5
   * 4.0
   * 4.5
   * 5.0

### 10.5 Short comment

Rules:

* Optional
* Max 500 characters

## 11. Navigation and App Flow

Use native SwiftUI navigation.

Recommended:

```swift
NavigationStack
```

Main app routing:

```txt
Launch
→ Check session
→ Signed out: Auth flow
→ Signed in but no profile: Onboarding profile flow
→ Signed in with profile: Main tab app
```

### 11.1 Main tab structure

Initial tabs:

```txt
Home
Search
Log/Profile shortcut
Profile
Settings
```

Alternative initial tabs:

```txt
Home
Search
Profile
```

For early stages, keep tabs simple.

### 11.2 Stage 1 navigation

Before catalogue exists:

```txt
Signed out:
- Login
- Signup

Signed in without profile:
- Create Profile

Signed in with profile:
- Home empty state
- Profile
- Edit Profile
- Settings
```

### 11.3 Stage 2 navigation

After catalogue exists:

```txt
- Search
- Music Detail
```

### 11.4 Stage 3 navigation

After logging exists:

```txt
- Log Music Sheet
- Rating Input
- Recent Logs on Profile
```

## 12. Core Screens

### 12.1 Login screen

Fields:

* Email
* Password

Actions:

* Log in
* Go to signup
* Forgot password later

Requirements:

* Polished mobile layout
* Clear errors
* Loading state
* Disabled submit while loading

### 12.2 Signup screen

Fields:

* Email
* Password

Actions:

* Sign up
* Go to login

Requirements:

* Clear validation
* Clear auth errors
* Redirect to profile onboarding after success

### 12.3 Onboarding profile screen

Fields:

* Username
* Display name
* Bio optional
* Account visibility

Requirements:

* Username validation
* Username uniqueness handled gracefully
* Save profile
* Redirect to main app

### 12.4 Home screen

Stage 1:

* Empty state
* Link to profile
* Link to settings

Later:

* Feed of friend/taste activity

### 12.5 Profile screen

Shows:

* Avatar placeholder
* Display name
* Username
* Bio
* Empty state:
   * "Your music journal will appear here."
* Edit profile button if owner

Later shows:

* Recent logs
* Favourite shelf
* Reviews
* Lists
* Profile song

### 12.6 Edit profile screen

Fields:

* Username
* Display name
* Bio
* Account visibility
* Default rating visibility
* Avatar later

Actions:

* Save
* Cancel

Requirements:

* Loading state
* Error state
* Success feedback
* Cannot edit another profile

### 12.7 Search screen

Stage 2.
Features:

* Search text field
* Result list
* Empty state
* External search fallback later

### 12.8 Music detail screen

Stage 2.
Shows:

* Cover art
* Title
* Artist
* Release type
* Release date
* Tracklist if available
* Rate/log button placeholder

### 12.9 Log music sheet

Stage 3.
Fields:

* Rating input
* Short comment
* Visibility
* Listened date optional

Actions:

* Publish log
* Cancel

Requirements:

* 500 character limit
* Accessible rating control
* Loading/error states

## 13. Design System

### 13.1 Visual direction

The app should feel:

* Refined
* Indie
* Minimalist
* Calm
* Tasteful
* Personal
* Mobile-native
* Not corporate
* Not SaaS-dashboard-like

### 13.2 Required reusable components

Create:

```txt
MJButton
MJTextField
MJTextArea
MJCard
MJAvatar
MJEmptyState
MJLoadingView
MJErrorView
MJRatingView
MusicWorkCard
ProfileHeader
```

### 13.3 Typography

Use native iOS typography initially.
Guidance:

* Large, elegant titles.
* Readable body text.
* Do not overuse heavy weights.
* Let album artwork and user writing breathe.

### 13.4 Colour

Start with system-adaptive light/dark support.
Initial approach:

* Use semantic colours.
* Avoid hard-coded colours everywhere.
* Create central design tokens.

### 13.5 Empty states

Empty states are important.
They should feel intentional, not unfinished.
Examples:

* Profile: "Your music journal will appear here."
* Home: "Follow friends and log music to start shaping your feed."
* Search: "Search for an album, EP, track, or single."

## 14. Service Layer

### 14.1 AuthService

Responsibilities:

* Sign up
* Log in
* Log out
* Get current session
* Observe auth state

Methods:

```swift
func signUp(email: String, password: String) async throws
func signIn(email: String, password: String) async throws
func signOut() async throws
func currentUserId() async throws -> UUID?
```

### 14.2 ProfileService

Responsibilities:

* Fetch profile by user id
* Fetch profile by username
* Create profile
* Update profile
* Check username availability if needed

Methods:

```swift
func fetchCurrentUserProfile() async throws -> Profile?
func fetchProfile(username: String) async throws -> Profile?
func createProfile(_ input: ProfileInput) async throws -> Profile
func updateProfile(_ input: ProfileUpdateInput) async throws -> Profile
```

### 14.3 MusicCatalogueService

Stage 2.
Responsibilities:

* Search internal catalogue
* Fetch music work detail
* Call Edge Function for external music search later
* Import selected metadata later

Methods:

```swift
func searchMusic(query: String) async throws -> [MusicWork]
func fetchMusicWork(id: UUID) async throws -> MusicWork
```

### 14.4 RatingService

Stage 3.
Responsibilities:

* Create/update rating
* Fetch user rating for music work

Methods:

```swift
func upsertRating(musicWorkId: UUID, value: Double?, visibility: ContentVisibility) async throws -> Rating
func fetchMyRating(musicWorkId: UUID) async throws -> Rating?
```

### 14.5 LogService

Stage 3.
Responsibilities:

* Create log
* Fetch logs for profile
* Fetch public logs for music work

Methods:

```swift
func createLog(_ input: LogInput) async throws -> Log
func fetchProfileLogs(username: String) async throws -> [Log]
func fetchMusicWorkLogs(musicWorkId: UUID) async throws -> [Log]
```

## 15. Stage Plan

### Stage 0 — iOS project foundation

Goal:
Create a clean native iOS project foundation.

Implement:

* Xcode project
* SwiftUI app lifecycle
* Folder structure
* Supabase dependency
* Supabase client provider
* Environment config
* Basic design system components
* App router skeleton
* Placeholder screens
* Unit test target
* UI test target
* README

Do not implement auth yet beyond scaffolding.

Acceptance criteria:

* App builds.
* App runs in simulator.
* Supabase client initialises from config.
* No secrets are hard-coded.
* Placeholder navigation works.
* Unit tests run.
* UI tests run.
* README explains setup.

### Stage 1 — Auth and basic profiles

Goal:
Users can sign up, log in, create a profile, edit it, and view their public profile.

Implement:

* Supabase Auth email/password
* Session persistence
* Auth state manager
* Login screen
* Signup screen
* Onboarding profile screen
* Profile table migration
* Profile RLS policies
* Profile service
* Profile screen
* Edit profile screen
* Logout
* Validation
* Tests

Acceptance criteria:

* User can sign up.
* User can log in.
* User can log out.
* User must create profile after signup.
* User can edit own profile.
* User cannot edit another profile.
* Public profile loads by username.
* Unknown username shows polished empty/404 state.
* Validation works.
* RLS policies exist.
* App works after restart with persisted session.

### Stage 2 — Seeded music catalogue

Goal:
Users can search for seeded music and open music detail pages.

Implement:

* `artists`
* `music_works`
* `release_editions`
* `tracks`
* Seed script or manual seed SQL
* Music search screen
* Music detail screen
* Cover art display
* Tracklist display where available
* Placeholder rate/log button

Acceptance criteria:

* User can search seeded albums/tracks.
* User can open a music detail page.
* Empty search state works.
* Music page looks polished.
* Artists are visible but not reviewable.

### Stage 3 — Ratings and logs

Goal:
Users can rate/log music and see their logs on their profile.

Implement:

* `ratings`
* `rating_history`
* `logs`
* Rating input
* Log music sheet
* Rating upsert
* Short comment
* Visibility
* Profile recent logs
* Music page public logs

Acceptance criteria:

* User can rate music 0.5–5 stars.
* User can log without rating.
* User can add a short comment.
* 500 character limit is enforced.
* User can update rating.
* Rating history is stored.
* Profile shows recent logs.
* Music page shows public logs.
* Private logs are not visible to others.

### Stage 4 — Long reviews

Goal:
Users can write longer reviews attached to music.

Implement:

* `reviews`
* Review editor
* Draft/publish
* Review detail screen
* Reviews on profile
* Reviews on music page

Acceptance criteria:

* User can draft a review.
* User can publish a review.
* Review persists safely.
* Drafts are private.
* Published reviews show on profile/music page.
* Typography is polished.

### Stage 5 — Listen later and lists

Goal:
Users can save music and create basic lists.

Implement:

* `saves`
* `lists`
* `list_items`
* Listen later screen
* Create/edit list
* Add/remove/reorder list items
* Public/private lists

Acceptance criteria:

* User can save music to listen later.
* User can create list.
* User can add music to list.
* User can reorder list.
* Private lists are hidden.
* Lists display attractively.

### Stage 6 — Social v0

Goal:
Users can follow/friend others and see a simple feed.

Implement:

* `relationships`
* `likes`
* Follow public users
* Request private profile access
* Basic home feed
* Likes on logs/reviews/lists

Acceptance criteria:

* User can follow public profile.
* User can request access to private profile.
* Feed shows followed users' activity.
* Feed respects privacy.
* User can like supported content.

## 16. Implementation Rules for Claude/Cursor/Codex

When implementing:

* Only implement the requested stage.
* Do not jump ahead.
* Keep changes small and reviewable.
* Explain assumptions.
* Add tests with each stage.
* Keep app building at all times.
* Avoid placeholder logic for security-sensitive flows.
* Do not expose API secrets in the iOS app.
* Put external API calls behind Supabase Edge Functions.
* Prefer simple, readable Swift over clever abstractions.
* Use `async/await`.
* Keep UI native and polished.
* Preserve mobile-first design.
* Add loading, empty, and error states.

## 17. Stage 0 Claude Prompt

Use this prompt for Claude/Cursor:

```txt
You are helping implement a native iOS SwiftUI app called Social Music Journal.

Use the attached iOS technical spec as the source of truth.

Implement Stage 0 only: iOS project foundation.

Do not implement authentication, profiles, music catalogue, ratings, logs, reviews, lists, social features, or integrations yet.

Required stack:
- Swift
- SwiftUI
- iOS 17+
- Swift Package Manager
- Supabase Swift client
- XCTest
- XCUITest
- SwiftLint if practical
- SwiftFormat if practical

Tasks:
1. Create or update the Xcode project.
2. Set up the folder structure:
   - App
   - Core/Supabase
   - Core/Networking
   - Core/Models
   - Core/Validation
   - Core/DesignSystem
   - Core/Utilities
   - Features/Auth
   - Features/Onboarding
   - Features/Home
   - Features/Profile
   - Features/MusicSearch
   - Features/MusicDetail
   - Features/Logging
   - Features/Settings
   - Services
   - Tests
3. Add Supabase Swift dependency through Swift Package Manager.
4. Create SupabaseClientProvider.
5. Load Supabase URL and anon key from configuration, not hard-coded source.
6. Add basic AppAuthState enum and AppRouter skeleton.
7. Create placeholder screens:
   - LoginView
   - SignupView
   - OnboardingProfileView
   - HomeView
   - ProfileView
   - EditProfileView
   - SettingsView
   - MusicSearchView
8. Create initial design system components:
   - MJButton
   - MJTextField
   - MJCard
   - MJAvatar
   - MJEmptyState
   - MJLoadingView
   - MJErrorView
9. Ensure the app launches into a placeholder route and the UI is mobile-first, refined, minimalist, and not dashboard-like.
10. Add unit test target with at least one passing test.
11. Add UI test target with a launch smoke test.
12. Add README with setup instructions, dependency instructions, configuration instructions, and current stage status.

Acceptance criteria:
- App builds.
- App runs in simulator.
- Supabase client can be initialised from config.
- No secrets are hard-coded.
- Placeholder navigation works.
- Tests run.
- README is accurate.
- No future-stage features are implemented.

After implementation, summarise:
1. Files changed.
2. Dependencies added.
3. How to configure Supabase.
4. How to run the app.
5. How to run tests.
6. Any assumptions or limitations.
```

## 18. Stage 1 Claude Prompt

Use this prompt for Claude/Cursor after Stage 0 is complete:

```txt
You are helping implement a native iOS SwiftUI app called Social Music Journal.

Use the attached iOS technical spec as the source of truth.

Implement Stage 1 only: Supabase Auth and basic profiles.

Assume Stage 0 is complete.

Do not implement music catalogue, ratings, logs, reviews, lists, social feed, follows, comments, streaming integrations, or admin tools yet.

Required stack:
- Swift
- SwiftUI
- iOS 17+
- Supabase Swift client
- Supabase Auth
- Supabase Postgres
- Supabase Storage only if avatar upload is included
- XCTest
- XCUITest

Backend tasks:
1. Create Supabase migration for profiles table:
   - id uuid primary key default gen_random_uuid()
   - user_id uuid references auth.users(id) on delete cascade unique not null
   - username text unique not null
   - display_name text not null
   - avatar_url text
   - bio text
   - account_visibility text default 'public'
   - default_rating_visibility text default 'public'
   - show_stats boolean default true
   - show_recent_activity boolean default true
   - created_at timestamptz default now()
   - updated_at timestamptz default now()
2. Add constraints:
   - account_visibility in ('public', 'private')
   - default_rating_visibility in ('public', 'friends', 'private')
   - bio max 160 characters
3. Add indexes on username and user_id.
4. Enable RLS on profiles.
5. Add RLS policies:
   - Public profiles readable by all.
   - Authenticated users can read their own profile.
   - Authenticated users can insert their own profile.
   - Authenticated users can update only their own profile.
   - Users cannot update other users' profiles.

iOS tasks:
1. Implement AuthSessionManager.
2. Implement AuthService:
   - signUp(email, password)
   - signIn(email, password)
   - signOut()
   - currentUserId()
3. Implement ProfileService:
   - fetchCurrentUserProfile()
   - fetchProfile(username)
   - createProfile(input)
   - updateProfile(input)
4. Implement models:
   - Profile
   - AccountVisibility
   - ContentVisibility
   - ProfileInput
   - ProfileUpdateInput
5. Implement validation:
   - username required, lower-case, 3–24 chars, a-z, 0-9, underscore, dot
   - username cannot start/end with dot
   - username cannot contain consecutive dots
   - display name required, 1–50 chars
   - bio optional, max 160 chars
6. Implement LoginView:
   - email/password
   - loading state
   - error state
   - navigation to signup
7. Implement SignupView:
   - email/password
   - loading state
   - error state
   - after signup, route to onboarding profile creation
8. Implement OnboardingProfileView:
   - username
   - display name
   - bio
   - account visibility
   - validation
   - create profile
9. Implement HomeView:
   - protected
   - if signed in but no profile, route to onboarding
   - otherwise show polished empty state
10. Implement ProfileView:
   - public profile by username
   - avatar placeholder
   - display name
   - username
   - bio
   - empty state for future music journal content
   - edit button only for own profile
11. Implement EditProfileView:
   - edit username
   - display name
   - bio
   - account visibility
   - default rating visibility
   - save changes
12. Implement logout.
13. Ensure session persists across app restart.

Testing:
1. Unit tests for username validation.
2. Unit tests for display name validation.
3. Unit tests for bio validation.
4. Unit tests for enum decoding if useful.
5. UI test that app launches.
6. UI test for login screen rendering.
7. UI test for signup screen rendering.

Acceptance criteria:
- User can sign up.
- User can log in.
- User can log out.
- User must create profile after signup.
- User can edit own profile.
- User cannot edit another user's profile.
- Username uniqueness is enforced.
- Profile page loads by username.
- Unknown username shows polished empty/404 state.
- Validation works.
- RLS policies exist.
- App works after restart with persisted session.
- UI works on iPhone-sized screens.
- Loading, empty, and error states exist.
- No future-stage features are implemented.

After implementation, summarise:
1. Files changed.
2. Migrations added.
3. RLS policies added.
4. App behaviours implemented.
5. Tests added.
6. How to run migrations.
7. How to run the app.
8. Any known limitations before Stage 2.
```

## 19. Immediate Build Recommendation

Start with the native iOS app and Supabase project only.
Do not start with Spotify login/import.
Recommended first milestone:

```txt
User can install/run the app → sign up → create profile → view their profile → edit profile → log out → log back in
```

Only after that is solid should you add music catalogue/search.
