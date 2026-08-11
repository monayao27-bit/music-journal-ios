import SwiftUI

struct MusicSearchResultRow: View {
    let result: MusicSearchResult

    var body: some View {
        HStack(spacing: 14) {
            AsyncImage(url: result.coverArtURL) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Image(systemName: "music.note")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.quaternary)
            }
            .frame(width: 58, height: 58)
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(result.title).font(MJTypography.workTitle).lineLimit(1)
                Text(result.artistDisplayName).foregroundStyle(.secondary).lineLimit(1)
                Text(result.workType.title).font(.caption).foregroundStyle(.tertiary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
    }
}
