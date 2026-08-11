import SwiftUI

enum MJTypography {
    /// SwiftUI's serif design uses New York on supported iOS versions.
    static func display(size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .serif)
    }

    static var headline: Font {
        .system(.headline, design: .serif).weight(.medium)
    }

    static var workTitle: Font {
        .system(.title3, design: .serif).weight(.medium)
    }

    static var personalVoice: Font {
        .system(.body, design: .serif).italic()
    }

    static var personalExcerpt: Font {
        .system(.subheadline, design: .serif).italic()
    }

    static var uiLabel: Font {
        .system(.subheadline, design: .default).weight(.medium)
    }

    static var button: Font {
        .system(.headline, design: .default)
    }
}
