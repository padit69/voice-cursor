import SwiftUI

struct HomeWindow: View {
    @Environment(AppEnvironment.self) private var environment

    var body: some View {
        Form {
            Section {
                HStack(spacing: 10) {
                    Image(systemName: environment.dictationCoordinator.menuBarSystemImage)
                        .font(.system(size: 18, weight: .semibold))
                        .frame(width: 28)
                        .foregroundStyle(environment.dictationCoordinator.isRecording ? .red : .accentColor)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(environment.dictationCoordinator.state.displayName)
                            .font(.system(size: 13, weight: .semibold))
                        Text(environment.dictationCoordinator.state.detailText)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    StatusBadge(
                        text: environment.settingsStore.settings.autoPasteTranscript ? "Auto Paste On" : "Auto Paste Off",
                        tint: environment.settingsStore.settings.autoPasteTranscript ? .green : .secondary
                    )
                }
            } header: {
                Text("VoiceCursor")
                    .settingsSectionHeader()
            }

            Section {
                Text(transcriptText)
                    .font(.system(size: 13))
                    .foregroundStyle(environment.dictationCoordinator.transcriptPreview.isEmpty ? .secondary : .primary)
                    .frame(maxWidth: .infinity, minHeight: 110, alignment: .topLeading)
                    .textSelection(.enabled)
            } header: {
                Text("Transcript")
                    .settingsSectionHeader()
            }

            Section {
                HStack(spacing: 10) {
                    Button {
                        environment.dictationCoordinator.toggleRecording()
                    } label: {
                        Label(
                            environment.dictationCoordinator.primaryActionTitle,
                            systemImage: environment.dictationCoordinator.primaryActionSystemImage
                        )
                    }
                    .keyboardShortcut(.return, modifiers: [])

                    if environment.dictationCoordinator.isRecording {
                        Button(role: .destructive) {
                            environment.dictationCoordinator.cancelRecording()
                        } label: {
                            Label("Cancel", systemImage: "xmark.circle")
                        }
                    }

                    Spacer()

                    Button {
                        environment.openSettingsWindow()
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                }

                Picker("Recording Provider", selection: recordingProviderBinding) {
                    ForEach(environment.settingsStore.settings.providerProfiles) { profile in
                        Text(profile.name).tag(profile.id)
                    }
                }
                .pickerStyle(.menu)
            } header: {
                Text("Controls")
                    .settingsSectionHeader()
            }

            Section {
                LabeledContent("Provider") {
                    SettingsValueText(text: environment.settingsStore.settings.selectedProvider.name)
                }
                LabeledContent("Language") {
                    SettingsValueText(text: environment.settingsStore.settings.recognitionLanguage.displayName)
                }
                LabeledContent("Accessibility") {
                    StatusBadge(
                        text: environment.permissionService.accessibilityStatus.displayName,
                        tint: environment.permissionService.accessibilityStatus == .allowed ? .green : .red
                    )
                }
            } header: {
                Text("Current Setup")
                    .settingsSectionHeader()
            }
        }
        .formStyle(.grouped)
        .scrollContentBackground(.visible)
        .frame(minWidth: 560, minHeight: 440, alignment: .topLeading)
        .onAppear {
            environment.showDockIconForUserWindow()
        }
        .onDisappear {
            environment.hideDockIconIfNoUserWindow()
        }
    }

    private var transcriptText: String {
        if environment.dictationCoordinator.transcriptPreview.isEmpty {
            "Transcript preview appears here after recording stops."
        } else {
            environment.dictationCoordinator.transcriptPreview
        }
    }

    private var recordingProviderBinding: Binding<String> {
        Binding {
            environment.settingsStore.settings.selectedProviderID
        } set: { value in
            environment.settingsStore.settings.selectedProviderID = value
            environment.settingsStore.settings.ensureValidSelection()
        }
    }
}

#Preview("Home") {
    HomeWindow()
        .environment(PreviewSupport.environment())
}
