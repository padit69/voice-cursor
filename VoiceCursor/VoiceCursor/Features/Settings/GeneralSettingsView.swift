import SwiftUI

struct GeneralSettingsView: View {
    @Environment(AppEnvironment.self) private var environment

    var body: some View {
        SettingsPane("General") {
            SettingsGroup("Recognition") {
                SettingsRow("Language") {
                    Picker("Language", selection: binding(\.recognitionLanguage)) {
                        ForEach(RecognitionLanguage.allCases) { language in
                            Text(language.displayName).tag(language)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                }

                SettingsDivider()

                SettingsRow("Recording Provider", subtitle: "Provider used when you press the microphone.") {
                    Picker("Recording Provider", selection: binding(\.selectedProviderID)) {
                        ForEach(environment.settingsStore.settings.providerProfiles) { profile in
                            Text(profile.name).tag(profile.id)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                }
            }

            SettingsGroup("Behavior") {
                SettingsRow("Floating Microphone", subtitle: "Keep the compact recorder available above other windows.") {
                    Toggle("", isOn: binding(\.floatingMicrophoneEnabled))
                        .labelsHidden()
                }

                SettingsDivider()

                SettingsRow("Auto Paste", subtitle: "Paste the transcript into the app that was focused before recording.") {
                    Toggle("", isOn: binding(\.autoPasteTranscript))
                        .labelsHidden()
                }

                SettingsDivider()

                SettingsRow("Terminal Safe Paste", subtitle: "Reduce risky shell characters before pasting into terminal apps.") {
                    Toggle("", isOn: binding(\.terminalSafePaste))
                        .labelsHidden()
                }
            }

            SettingsGroup("Current Session") {
                SettingsRow("Status") {
                    StatusBadge(text: environment.dictationCoordinator.state.displayName)
                }

                if environment.dictationCoordinator.isRecording {
                    SettingsDivider()

                    SettingsRow("Recording") {
                        Spacer(minLength: 0)

                        Button(role: .destructive) {
                            environment.dictationCoordinator.cancelRecording()
                        } label: {
                            Label("Cancel", systemImage: "xmark.circle")
                        }
                    }
                }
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
        GeneralSettingsView()
            .environment(PreviewSupport.environment())
    }
    .frame(width: 760, height: 500)
}
