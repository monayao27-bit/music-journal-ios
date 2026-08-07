import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Journal") {
                    Label("Preferences will appear here", systemImage: "slider.horizontal.3")
                        .foregroundStyle(.secondary)
                }
                Section("Foundation") {
                    Text("Stage 0")
                    Text("No account or data settings are available yet.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
        }
    }
}
