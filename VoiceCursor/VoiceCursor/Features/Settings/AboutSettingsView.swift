import SwiftUI

struct AboutSettingsView: View {
    @Environment(AppEnvironment.self) private var environment

    var body: some View {
        SettingsPane("About") {
            SettingsGroup("VoiceCursor") {
                SettingsRow("Version") {
                    Text(version)
                        .foregroundStyle(.secondary)
                }

                SettingsDivider()

                SettingsRow("Build") {
                    Text(build)
                        .foregroundStyle(.secondary)
                }

                SettingsDivider()

                SettingsRow("Bundle ID") {
                    Text(Bundle.main.bundleIdentifier ?? "Unknown")
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }

            SettingsGroup("Providers") {
                ForEach(environment.settingsStore.settings.providerProfiles) { provider in
                    HStack {
                        Label(provider.name, systemImage: icon(for: provider.kind))
                            .font(.system(size: 13))
                        Spacer()
                        Text(provider.kind.displayName)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(minHeight: 42)

                    if provider.id != environment.settingsStore.settings.providerProfiles.last?.id {
                        SettingsDivider()
                    }
                }
            }
        }
    }

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private var build: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    private func icon(for kind: ProviderProfile.Kind) -> String {
        switch kind {
        case .appleLocal:
            "apple.logo"
        case .whisperCLI:
            "terminal"
        case .http:
            "network"
        }
    }
}

#Preview("About Settings") {
    NavigationSplitView {
        Text("Sidebar")
    } detail: {
        AboutSettingsView()
            .environment(PreviewSupport.environment())
    }
    .frame(width: 760, height: 500)
}
