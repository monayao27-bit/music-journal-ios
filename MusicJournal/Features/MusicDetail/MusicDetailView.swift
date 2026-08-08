import SwiftUI

struct MusicDetailView: View {
    let musicWorkID: UUID
    let service: (any MusicCatalogueServing)?
    let ratingService: RatingService?
    let logService: LogService?
    @State private var detail: MusicWorkDetail?
    @State private var errorMessage: String?
    @State private var isLoading = true
    @State private var existingRating: Rating?
    @State private var publicLogs: [Log] = []
    @State private var isShowingLogSheet = false

    init(
        musicWorkID: UUID,
        service: (any MusicCatalogueServing)?,
        ratingService: RatingService? = nil,
        logService: LogService? = nil,
    ) {
        self.musicWorkID = musicWorkID
        self.service = service
        if let ratingService, let logService {
            self.ratingService = ratingService
            self.logService = logService
        } else {
            do {
                let client = try SupabaseClientProvider.makeClient()
                self.ratingService = ratingService ?? RatingService(client: client)
                self.logService = logService ?? LogService(client: client)
            } catch {
                self.ratingService = ratingService
                self.logService = logService
            }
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
                        .font(.system(size: 32, weight: .medium, design: .serif))
                    Text(detail.musicWork.artistDisplayName)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                    Text(metadata(for: detail.musicWork))
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                }

                MJButton(title: "Rate or log") {
                    isShowingLogSheet = true
                }

                if !detail.tracks.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tracklist").font(.title3.weight(.medium))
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
                    Text("Recent logs").font(.title3.weight(.medium))
                    if publicLogs.isEmpty {
                        Text("No public logs yet.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(publicLogs) { log in
                            LogRow(log: log)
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
    }

    private func metadata(for work: MusicWork) -> String {
        let date = work.releaseDate.map { $0.formatted(date: .abbreviated, time: .omitted) }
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
        guard let logService else { return }
        do {
            publicLogs = try await logService.fetchMusicWorkLogs(musicWorkID: musicWorkID)
            if let ratingService {
                existingRating = try await ratingService.fetchMyRating(musicWorkID: musicWorkID)
            }
        } catch {
            // Detail data remains useful when supplemental journal data is unavailable.
        }
    }
}
