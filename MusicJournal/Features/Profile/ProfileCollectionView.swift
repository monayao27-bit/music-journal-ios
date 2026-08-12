import SwiftUI

enum ProfileCollectionKind: String {
    case saves
    case logs

    var title: String { self == .saves ? "Listen later" : "Logs" }
}

struct ProfileCollectionView: View {
    let kind: ProfileCollectionKind
    let username: String
    let isOwner: Bool
    let savesService: (any SavesServing)?
    @State private var saves: [Save] = []
    @State private var logs: [Log] = []
    @State private var errorMessage: String?
    @State private var isLoading = true

    init(
        kind: ProfileCollectionKind,
        username: String,
        isOwner: Bool,
        savesService: (any SavesServing)? = nil
    ) {
        self.kind = kind
        self.username = username
        self.isOwner = isOwner
        if let savesService {
            self.savesService = savesService
        } else {
            self.savesService = try? SavesService(client: SupabaseClientProvider.makeClient())
        }
    }

    var body: some View {
        Group {
            if isLoading {
                MJLoadingView(message: "Loading \(kind.title.lowercased())…")
            } else if let errorMessage {
                MJErrorView(message: errorMessage, retry: { Task { await load() } })
            } else if rows.isEmpty {
                MJEmptyState(
                    title: "Nothing here yet",
                    message: kind == .saves ? "Save music to return to it later." : "Listening notes will appear here.",
                    systemImage: kind == .saves ? "bookmark" : "book.closed"
                )
            } else {
                List(rows) { row in
                    NavigationLink {
                        MusicDetailView(musicWorkID: row.work.id, service: makeMusicCatalogueService())
                    } label: {
                        ProfileMusicRow(work: row.work, comment: row.comment)
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle(kind.title)
        .task { await load() }
    }

    private var rows: [ProfileCollectionRow] {
        switch kind {
        case .saves:
            saves.compactMap { save in save.musicWork.map { ProfileCollectionRow(id: save.id, work: $0, comment: nil) } }
        case .logs:
            logs.compactMap { log in log.musicWork.map { ProfileCollectionRow(id: log.id, work: $0, comment: log.shortComment) } }
        }
    }

    private func load() async {
        isLoading = true
        errorMessage = nil
        do {
            switch kind {
            case .saves:
                guard isOwner, let savesService else { saves = []; break }
                saves = try await savesService.fetchMySaves()
            case .logs:
                let client = try SupabaseClientProvider.makeClient()
                logs = try await LogService(client: client).fetchProfileLogs(username: username)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

private struct ProfileCollectionRow: Identifiable {
    let id: UUID
    let work: MusicWork
    let comment: String?
}

struct ProfileMusicRow: View {
    let work: MusicWork
    let comment: String?

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AsyncImage(url: work.coverArtURL) { image in image.resizable().scaledToFill() } placeholder: {
                Image(systemName: "music.note").frame(maxWidth: .infinity, maxHeight: .infinity).background(.quaternary)
            }
            .frame(width: 58, height: 58)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(work.title).font(MJTypography.headline).lineLimit(1)
                Text(work.artistDisplayName).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                if let comment, !comment.isEmpty {
                    Text(comment).font(MJTypography.personalExcerpt).foregroundStyle(.secondary).lineLimit(2)
                }
            }
        }
        .padding(.vertical, 3)
    }
}

private func makeMusicCatalogueService() -> (any MusicCatalogueServing)? {
    try? MusicCatalogueService(client: SupabaseClientProvider.makeClient())
}
