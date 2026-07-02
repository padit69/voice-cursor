import SwiftUI

struct GeneralSettingsView: View {
    @Environment(AppEnvironment.self) private var environment

    var body: some View {
        Group {
            Section {
                Picker("Language", selection: binding(\.recognitionLanguage)) {
                    ForEach(RecognitionLanguage.allCases) { language in
                        Text(language.displayName).tag(language)
                    }
                }

                Picker("Recording Provider", selection: binding(\.selectedProviderID)) {
                    ForEach(environment.settingsStore.settings.providerProfiles) { profile in
                        Text(profile.name).tag(profile.id)
                    }
                }
            } header: {
                Text("Recognition")
                    .settingsSectionHeader()
            } footer: {
                Text("Provider used when you press the microphone.")
                    .settingsSectionFooter()
            }

            Section {
                Toggle("Show floating microphone", isOn: binding(\.floatingMicrophoneEnabled))
                Toggle("Automatically paste transcript", isOn: binding(\.autoPasteTranscript))
                Toggle("Terminal safe paste", isOn: binding(\.terminalSafePaste))
            } header: {
                Text("Behavior")
                    .settingsSectionHeader()
            } footer: {
                Text("Terminal safe paste reduces risky shell characters before pasting into terminal apps.")
                    .settingsSectionFooter()
            }

            Section {
                LabeledContent("Status") {
                    StatusBadge(text: environment.dictationCoordinator.state.displayName)
                }

                if environment.dictationCoordinator.isRecording {
                    Button(role: .destructive) {
                        environment.dictationCoordinator.cancelRecording()
                    } label: {
                        Label("Cancel Recording", systemImage: "xmark.circle")
                    }
                }
            } header: {
                Text("Current Session")
                    .settingsSectionHeader()
            }
        }
    }

    private func binding<Value>(_ keyPath: WritableKeyPath<AppSettings, Value>) -> Binding<Value> {
        Binding {
            environment.settingsStore.settings[keyPath: keyPath]
        } set: { value in
            environment.settingsStore.settings[keyPath: keyPath] = value
        }
    }
}

#Preview("General Settings") {
    NavigationSplitView {
        Text("Sidebar")
    } detail: {
        Form {
            GeneralSettingsView()
                .environment(PreviewSupport.environment())
        }
        .formStyle(.grouped)
        .navigationTitle("General")
    }
    .frame(width: 760, height: 500)
}
