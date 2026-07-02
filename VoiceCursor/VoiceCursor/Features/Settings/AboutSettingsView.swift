import SwiftUI

struct AboutSettingsView: View {
    @Environment(AppEnvironment.self) private var environment

    var body: some View {
        Group {
            Section {
                LabeledContent("Version") {
                    SettingsValueText(text: version)
                }

                LabeledContent("Build") {
                    SettingsValueText(text: build)
                }

                LabeledContent("Bundle ID") {
                    SettingsValueText(text: Bundle.main.bundleIdentifier ?? "Unknown")
                }
            } header: {
                Text("VoiceCursor")
                    .settingsSectionHeader()
            }

            Section {
                ForEach(environment.settingsStore.settings.providerProfiles) { provider in
                    LabeledContent {
                        Text(provider.kind.displayName)
                            .foregroundStyle(.secondary)
                    } label: {
                        Label(provider.name, systemImage: icon(for: provider.kind))
                    }
                }
            } header: {
                Text("Providers")
                    .settingsSectionHeader()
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
        Form {
            AboutSettingsView()
                .environment(PreviewSupport.environment())
        }
        .formStyle(.grouped)
        .navigationTitle("About")
    }
    .frame(width: 760, height: 500)
}
