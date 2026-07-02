import SwiftUI

struct HomeWindow: View {
    @Environment(AppEnvironment.self) private var environment

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header
            transcriptPanel
            controls
            metadata
            Spacer(minLength: 0)
        }
        .padding(24)
        .frame(minWidth: 560, minHeight: 440, alignment: .topLeading)
        .onAppear {
            environment.showDockIconForUserWindow()
        }
        .onDisappear {
            environment.hideDockIconIfNoUserWindow()
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: environment.dictationCoordinator.menuBarSystemImage)
                .font(.system(size: 28, weight: .semibold))
                .frame(width: 42, height: 42)
                .foregroundStyle(environment.dictationCoordinator.isRecording ? .red : .accentColor)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 3) {
                Text("VoiceCursor")
                    .font(.system(size: 22, weight: .semibold))
                Text(environment.dictationCoordinator.state.detailText)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            StatusBadge(text: environment.dictationCoordinator.state.displayName)
        }
    }

    private var transcriptPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Transcript")
                .font(.system(size: 13, weight: .semibold))

            Text(transcriptText)
                .font(.system(size: 13))
                .foregroundStyle(environment.dictationCoordinator.transcriptPreview.isEmpty ? .secondary : .primary)
                .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
                .padding(12)
                .background(.quinary, in: RoundedRectangle(cornerRadius: 8))
        }
    }

    private var controls: some View {
        HStack(spacing: 10) {
            Button {
                environment.dictationCoordinator.toggleRecording()
            } label: {
                Label(
                    environment.dictationCoordinator.primaryActionTitle,
                    systemImage: environment.dictationCoordinator.primaryActionSystemImage
                )
            }
            .controlSize(.large)
            .keyboardShortcut(.return, modifiers: [])

            if environment.dictationCoordinator.isRecording {
                Button(role: .destructive) {
                    environment.dictationCoordinator.cancelRecording()
                } label: {
                    Label("Cancel", systemImage: "xmark.circle")
                }
                .controlSize(.large)
            }

            Spacer()

            Picker("Provider", selection: recordingProviderBinding) {
                ForEach(environment.settingsStore.settings.providerProfiles) { profile in
                    Text(profile.name).tag(profile.id)
                }
            }
            .labelsHidden()
            .frame(width: 190)

            SettingsLink {
                Label("Settings", systemImage: "gearshape")
            }
        }
    }

    private var metadata: some View {
        Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 10) {
            GridRow {
                Text("Provider").foregroundStyle(.secondary)
                Text(environment.settingsStore.settings.selectedProvider.name)
            }
            GridRow {
                Text("Language").foregroundStyle(.secondary)
                Text(environment.settingsStore.settings.recognitionLanguage.displayName)
            }
            GridRow {
                Text("Auto Paste").foregroundStyle(.secondary)
                Text(environment.settingsStore.settings.autoPasteTranscript ? "On" : "Off")
            }
            GridRow {
                Text("Accessibility").foregroundStyle(.secondary)
                Text(environment.permissionService.accessibilityStatus.displayName)
            }
        }
        .font(.system(size: 12))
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
