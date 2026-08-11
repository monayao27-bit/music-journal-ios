# Music Journal — Handover to UX/Aesthetic Session

## Current state

Native iOS SwiftUI social music journal, built from a written spec across Stages 0–4 and 6 (Stage 5 deliberately skipped — see below). The full core loop is functional and privacy-tested end to end: signup/login/profile, live Spotify search and catalogue import, ratings and short logs, long-form reviews, and social (follow requests, feed, likes, private-profile discovery). App builds and runs clean on Simulator. All confirmed work is merged into `main`; no open pull request. This next session's scope is UX and visual polish only — no new backend features or tables.

## Stack & key locations

- Repo: `github.com/monayao27-bit/music-journal-ios`, local clone at `~/Projects/MusicJournal`
- Xcode project: `MusicJournal.xcodeproj` at repo root
- Backend: Supabase (Auth, Postgres + RLS, Edge Functions) — managed via the Supabase dashboard, no local Supabase CLI in use
- Music data: Spotify Web API via two Edge Functions (`music-search`, `music-import`), app-only Client Credentials auth — no per-user Spotify login anywhere in the app
- Design system: `MusicJournal/Core/DesignSystem/` (`MJButton`, `MJTextField`, `MJCard`, `MJAvatar`, `MJEmptyState`, `MJLoadingView`, `MJErrorView`, `MJRatingView`, etc.) — built specifically so a visual identity pass can happen centrally here, not screen by screen

## Stage completion

| Stage | Status |
|---|---|
| 0 — Foundation | Done |
| 1 — Auth & profiles | Done |
| 2 — Music search (Spotify) | Done |
| 3 — Ratings & logs | Done |
| 4 — Long reviews | Done |
| 5 — Lists / listen-later | Skipped (deliberate) |
| 6 — Social (follow, feed, likes) | Done |

## Decisions and rationale worth preserving

- Stage 5 was skipped in favor of doing Stage 6 next: the actual goal is friends using the app together, and a feed matters more to that than lists do.
- Stage 9 (blocking/reporting) is intentionally not built yet, but is considered a real requirement before real friends start using the app — not in scope for this session, should not be forgotten.
- Review bodies are plain text by design; rich text was judged a meaningfully bigger feature than this stage needed.
- Edge Functions are deployed via the Supabase dashboard's function editor, not the CLI — each function file is self-contained with no shared/imported code, since the dashboard deploys one file at a time.

## Validation performed

- Every RLS-bearing stage (1, 3, 4, 6) was verified using two separate real accounts, not just by reading the policy SQL — confirmed private/friends-only content is actually hidden from a second logged-in user.
- Full build and `Cmd+U` test suite passing on Simulator as of the last working session.

## Known, already-fixed bugs (context, not action items)

- Spotify's search endpoint had its max page size reduced (50→10, default 20→5); code already reflects the new limits.
- Music work release dates required a custom decoder — Postgres `date` vs. `timestamptz` mismatch, plus an explicit UTC pin to avoid local-timezone off-by-one-day errors.
- `.gitkeep` placeholder files were briefly getting bundled into the app via Xcode's synchronized-folder resource copying; excluded via a build-file exception set.

## Unresolved / open items

- Three Swift 6 "main-actor isolation" warnings on `MusicWork`, `MusicSearchResult`, and the shared date parser. A fix was drafted and handed off, but completion was not confirmed or committed before this handover — verify current state before assuming it's resolved.
- Workflow note if this session uses Codex at all: pushing a new commit to an already-merged branch does not auto-merge into `main`; it needs a fresh PR via GitHub's branch-compare view. Came up repeatedly during this build.

## Prioritized next actions (UX/aesthetic only)

1. Decide on a visual identity direction — open question at handover time. Current default (Codex's own choices) leans serif, editorial, minimal; decide whether to refine that or explore alternatives before touching code.
2. Consistency audit — confirm all six stages' screens genuinely reuse the shared design-system components rather than one-off styling that may have drifted in across separate build sessions.
3. States audit — review loading/empty/error states across all screens for real polish, not just presence.
4. Accessibility pass — verify VoiceOver labels and Dynamic Type support, especially on the rating input control, which the original spec called out explicitly.
