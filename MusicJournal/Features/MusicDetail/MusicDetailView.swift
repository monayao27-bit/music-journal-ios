import SwiftUI

struct MusicDetailView: View {
    let musicWorkID: UUID
    let service: (any MusicCatalogueServing)?
    @State private var detail: MusicWorkDetail?
    @State private var errorMessage: String?
    @State private var isLoading = true

    var body: some View {
        Group {
            if isLoading {
                MJLoadingView(message: "Loading music…")
            } else if let errorMessage {
                MJErrorView(message: errorMessage) {
                    await loadMusic()
                }
            } else if let detail {
                detailContent(detail)
            } else {
                MJErrorView(message: "Music could not be found.")
            }
        }
        .navigationTitle("Music")
        .navigationBarTitleDisplayMode(.inline)
        .task { await loadMusic() }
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

                MJButton(title: "Rate or log") { }
                    .disabled(true)
                    .opacity(0.45)
                    .accessibilityHint("Available in a later stage")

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
            }
            .padding(20)
        }
        .accessibilityIdentifier("music-detail")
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
}
