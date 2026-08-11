
import SwiftUI

struct MJTextField: View {
    let title: String
    @Binding var text: String
    var prompt: String = ""

    var body: some View {
        TextField(prompt, text: $text)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .mjFieldStyle()
            .accessibilityLabel(title)
    }
}
