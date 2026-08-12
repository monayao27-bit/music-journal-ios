import SwiftUI

struct AppearanceSettingsView: View {
    let sessionManager: AuthSessionManager
    @AppStorage("appearance_mode") private var appearanceRaw = AppearanceMode.system.rawValue
    @AppStorage("accent_color") private var accentRaw = AccentColor.transformativeTeal.rawValue
    @State private var errorMessage: String?

    private var appearance: AppearanceMode { AppearanceMode(rawValue: appearanceRaw) ?? .system }
    private var accent: AccentColor { AccentColor(rawValue: accentRaw) ?? .transformativeTeal }

    var body: some View {
        Form {
            Section("Theme") {
                Picker("Appearance", selection: $appearanceRaw) {
                    ForEach(AppearanceMode.allCases, id: \.rawValue) { mode in
                        Text(mode.title).tag(mode.rawValue)
                    }
                }
                .pickerStyle(.segmented)
            }
            Section("Accent colour") {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 16) {
                    ForEach(AccentColor.allCases, id: \.rawValue) { option in
                        Button {
                            selectAccent(option)
                        } label: {
                            VStack(spacing: 7) {
                                Circle()
                                    .fill(option.color)
                                    .frame(width: 36, height: 36)
                                    .overlay {
                                        if accent == option {
                                            Image(systemName: "checkmark")
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(.white)
                                        }
                                    }
                                    .overlay(Circle().stroke(.separator, lineWidth: 0.5))
                                Text(option.title)
                                    .font(.caption)
                                    .foregroundStyle(.primary)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.title)
                        .accessibilityValue(accent == option ? "Selected" : "")
                    }
                }
                .padding(.vertical, 6)
            }
            if let errorMessage {
                Section { Text(errorMessage).foregroundStyle(.red) }
            }
        }
        .navigationTitle("Appearance")
    }

    private func selectAccent(_ option: AccentColor) {
        let previous = accentRaw
        accentRaw = option.rawValue
        guard let profile = sessionManager.currentProfile else { return }
        Task {
            do {
                try await sessionManager.updateProfile(ProfileUpdateInput(profile: profile, accentColor: option))
            } catch {
                accentRaw = previous
                errorMessage = error.localizedDescription
            }
        }
    }
}
