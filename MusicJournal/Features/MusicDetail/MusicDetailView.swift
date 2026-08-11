import SwiftUI

struct MusicDetailView: View {
    let musicWorkID: UUID
    let service: (any MusicCatalogueServing)?
    let ratingService: RatingService?
    let logService: LogService?
    let reviewService: (any ReviewServing)?
    let savesService: (any SavesServing)?
    let sessionManager: AuthSessionManager?
    @State private var detail: MusicWorkDetail?
    @State private var errorMessage: String?
    @State private var isLoading = true
    @State private var existingRating: Rating?
    @State private var publicLogs: [Log] = []
    @State private var publicReviews: [Review] = []
    @State private var isSaved = false
    @State private var isSaveLoading = false
    @State private var saveErrorMessage: String?
    @State private var isShowingLogSheet = false
    @State private var isShowingReviewEditor = false

    init(
        musicWorkID: UUID,
        service: (any MusicCatalogueServing)?,
        ratingService: RatingService? = nil,
        logService: LogService? = nil,
        reviewService: (any ReviewServing)? = nil,
        savesService: (any SavesServing)? = nil,
        sessionManager: AuthSessionManager? = nil,
    ) {
        self.musicWorkID = musicWorkID
        self.service = service
        self.sessionManager = sessionManager
        do {
            let client = try SupabaseClientProvider.makeClient()
            self.ratingService = ratingService ?? RatingService(client: client)
            self.logService = logService ?? LogService(client: client)
            self.reviewService = reviewService ?? ReviewService(client: client)
            self.savesService = savesService ?? SavesService(client: client)
        } catch {
            self.ratingService = ratingService
            self.logService = logService
            self.reviewService = reviewService
            self.savesService = savesService
        }
    }

    var body: some View {
        Group {
            if isLoading {
                MJLoadingView(message: "Loading music…")
            } else if let errorMessage {
                MJErrorView(message: errorMessage, retry: { Task { @MainActor in await loadMusic() } })
            } else if let detail {
                detailContent(detail)
            } else {
                MJErrorView(message: "Music could not be found.")
            }
        }
        .navigationTitle("Music")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadMusic()
            await loadJournal()
            await loadSaveState()
        }
    }

    private func detailContent(_ detail: MusicWorkDetail) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                AsyncImage(url: detail.musicWork.coverArtURL) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Image(systemName: "music.note")
                        .font(.largeTitle)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .foregroundStyle(.secondary)
                        .background(.quaternary)
                }
                .frame(maxWidth: .infinity)
                .aspectRatio(1, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    Text(detail.musicWork.title)
                        .font(MJTypography.display(size: 32))
                    Text(detail.musicWork.artistDisplayName)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                    Text(metadata(for: detail.musicWork))
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                    if let value = existingRating?.value {
                        MJScoreBadge(score: value, label: "Your")
                    }
                }

                MJButton(title: "Rate or log") {
                    isShowingLogSheet = true
                }
                MJButton(title: isSaved ? "Saved to listen later" : "Save to listen later", style: .plain) {
                    toggleSave()
                }
                .disabled(savesService == nil || isSaveLoading)
                MJButton(title: "Write a review", style: .plain) {
                    isShowingReviewEditor = true
                }
                if let saveErrorMessage {
                    Text(saveErrorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                if !detail.tracks.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tracklist").font(MJTypography.workTitle)
                        ForEach(detail.tracks) { track in
                            HStack {
                                Text(track.trackNumber.map(String.init) ?? "–")
                                    .foregroundStyle(.tertiary)
                                    .frame(width: 24, alignment: .trailing)
                                VStack(alignment: .leading) {
                                    Text(track.title)
                                    if track.artistDisplayName != detail.musicWork.artistDisplayName {
                                        Text(track.artistDisplayName)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Recent logs").font(MJTypography.workTitle)
                    if publicLogs.isEmpty {
                        Text("No public logs yet.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(publicLogs) { log in
                            if let sessionManager {
                                AuthorProfileLink(userID: log.userID, sessionManager: sessionManager)
                            }
                            LogRow(log: log)
                            Divider()
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Reviews").font(MJTypography.workTitle)
                    if publicReviews.isEmpty {
                        Text("No published reviews yet.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(publicReviews) { review in
                            if let sessionManager {
                                AuthorProfileLink(userID: review.userID, sessionManager: sessionManager)
                            }
                            NavigationLink {
                                ReviewDetailView(
                                    reviewID: review.id,
                                    review: review,
                                    service: reviewService
                                )
                            } label: {
                                ReviewRow(review: review)
                            }
                            .buttonStyle(.plain)
                            Divider()
                        }
                    }
                }
            }
            .padding(20)
        }
        .accessibilityIdentifier("music-detail")
        .sheet(isPresented: $isShowingLogSheet) {
            LogMusicView(
                musicWorkID: musicWorkID,
                ratingService: ratingService,
                logService: logService,
                existingRating: existingRating,
                onPublished: {
                    Task { @MainActor in
                        await loadJournal()
                    }
                }
            )
        }
        .sheet(isPresented: $isShowingReviewEditor) {
            ReviewEditorView(
                musicWorkID: musicWorkID,
                service: reviewService,
                onSaved: { _ in
                    Task { @MainActor in
                        await loadJournal()
                    }
                }
            )
        }
    }

    private func metadata(for work: MusicWork) -> String {
        let date = work.releaseDate.map(MusicReleaseDate.displayString)
        return [work.workType.title, date].compactMap { $0 }.joined(separator: " · ")
    }

    private func loadMusic() async {
        guard let service else {
            errorMessage = "Music details are unavailable."
            isLoading = false
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            detail = try await service.fetchMusicWork(id: musicWorkID)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func loadJournal() async {
        if let logService {
            do {
                publicLogs = try await logService.fetchMusicWorkLogs(musicWorkID: musicWorkID)
            } catch {
                // Detail data remains useful when supplemental journal data is unavailable.
            }
        }
        if let ratingService {
            do {
                existingRating = try await ratingService.fetchMyRating(musicWorkID: musicWorkID)
            } catch {
                // A missing session should not prevent public music details from loading.
            }
        }
        if let reviewService {
            do {
                let reviews = try await reviewService.fetchMusicWorkReviews(musicWorkID: musicWorkID)
                publicReviews = reviews.filter { $0.status == .published }
            } catch {
                // Detail data remains useful when supplemental journal data is unavailable.
            }
        }
    }

    private func loadSaveState() async {
        guard let savesService else { return }
        do {
            isSaved = try await savesService.fetchMySaves().contains { $0.musicWorkID == musicWorkID }
        } catch {
            isSaved = false
        }
    }

    private func toggleSave() {
        guard let savesService else { return }
        isSaveLoading = true
        saveErrorMessage = nil
        Task {
            do {
                if isSaved {
                    try await savesService.removeSave(musicWorkID: musicWorkID)
                    isSaved = false
                } else {
                    _ = try await savesService.saveWork(musicWorkID: musicWorkID)
                    isSaved = true
                }
            } catch {
                saveErrorMessage = error.localizedDescription
            }
            isSaveLoading = false
        }
    }
}
