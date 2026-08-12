import SwiftUI

enum AppearanceMode: String, CaseIterable, Sendable {
    case system
    case light
    case dark

    var title: String { rawValue.capitalized }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
