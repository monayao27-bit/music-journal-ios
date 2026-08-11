import SwiftUI

struct RatingInputView: View {
    @Binding var value: Double?

    var body: some View {
        MJRatingView(value: $value)
            .accessibilityIdentifier("rating-input")
    }
}
