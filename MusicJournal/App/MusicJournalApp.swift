import SwiftUI

@main
struct MusicJournalApp: App {
    @AppStorage("appearance_mode") private var appearanceRaw = AppearanceMode.system.rawValue
    @AppStorage("accent_color") private var accentRaw = AccentColor.transformativeTeal.rawValue

    var body: some Scene {
        WindowGroup {
            AppRouter()
                .tint((AccentColor(rawValue: accentRaw) ?? .transformativeTeal).color)
                .preferredColorScheme((AppearanceMode(rawValue: appearanceRaw) ?? .system).colorScheme)
        }
    }
}
