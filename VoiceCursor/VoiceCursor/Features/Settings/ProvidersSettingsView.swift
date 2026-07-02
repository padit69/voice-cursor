import AppKit
import SwiftUI

struct ProvidersSettingsView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var editingProviderID: String = ProviderProfile.appleLocalID
    @State private var apiKey: String = ""

    var body: some View {
        SettingsPane("Providers") {
            SettingsGroup("Provider Library") {
                SettingsRow("Edit Provider", subtitle: "Choose the provider profile to configure.") {
                    Picker("Edit Provider", selection: editingProviderIDBinding) {
                        ForEach(environment.settingsStore.settings.providerProfiles) { profile in
                            Text(profile.name).tag(profile.id)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                }

                SettingsDivider()

                SettingsRow("Add Provider") {
                    HStack(spacing: 8) {
                        Button {
                            let profile = ProviderProfile.customHTTP()
                            environment.settingsStore.settings.providerProfiles.append(profile)
                            editingProviderID = profile.id
                            loadAPIKey()
                        } label: {
                            Label("HTTP", systemImage: "plus")
                        }

                        Button {
                            let profile = ProviderProfile.customWhisperCLI()
                            environment.settingsStore.settings.providerProfiles.append(profile)
                            editingProviderID = profile.id
                            loadAPIKey()
                        } label: {
                            Label("Whisper", systemImage: "plus")
                        }
                    }
                }

                SettingsDivider()

                SettingsRow("Defaults", subtitle: "Restore Apple Local, Whisper CLI, and OpenAI Compatible.") {
                    Button {
                        environment.settingsStore.resetProviderDefaults()
                        editingProviderID = ProviderProfile.appleLocalID
                        loadAPIKey()
                    } label: {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                    }
                }
            }

            if let profileBinding {
                SettingsGroup("Profile") {
                    ProviderEditorView(profile: profileBinding)
                }

                switch profileBinding.wrappedValue.kind {
                case .appleLocal:
                    AppleLocalProviderSettingsView()
                case .whisperCLI:
                    WhisperProviderSettingsView(profile: profileBinding)
                case .http:
                    HTTPProviderSettingsView(profile: profileBinding, apiKey: $apiKey) {
                        saveAPIKey(for: profileBinding.wrappedValue)
                    }
                }

                if !profileBinding.wrappedValue.isBuiltIn {
                    SettingsGroup("Danger Zone") {
                        SettingsRow("Delete Provider", subtitle: "Remove this custom provider profile.") {
                            Button(role: .destructive) {
                                let deletingID = profileBinding.wrappedValue.id
                                environment.settingsStore.deleteProvider(id: deletingID)
                                editingProviderID = environment.settingsStore.settings.providerProfiles.first?.id ?? ProviderProfile.appleLocalID
                                loadAPIKey()
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
        .onAppear {
            ensureEditingProviderExists()
            loadAPIKey()
        }
        .onChange(of: editingProviderID) { _, _ in
            loadAPIKey()
        }
    }

    private var editingProviderIDBinding: Binding<String> {
        Binding {
            ensureEditingProviderExists()
            return editingProviderID
        } set: { value in
            editingProviderID = value
        }
    }

    private var profileBinding: Binding<ProviderProfile>? {
        guard let index = environment.settingsStore.settings.providerProfiles.firstIndex(where: { $0.id == editingProviderID }) else {
            return nil
        }

        return Binding {
            environment.settingsStore.settings.providerProfiles[index]
        } set: { profile in
            environment.settingsStore.settings.providerProfiles[index] = profile
        }
    }

    private func loadAPIKey() {
        ensureEditingProviderExists()
        guard let profile = profileBinding?.wrappedValue else {
            apiKey = ""
            return
        }
        apiKey = environment.keychainStore.secret(account: profile.apiKeyAccount)
    }

    private func saveAPIKey(for profile: ProviderProfile) {
        try? environment.keychainStore.saveSecret(apiKey, account: profile.apiKeyAccount)
    }

    private func ensureEditingProviderExists() {
        let profiles = environment.settingsStore.settings.providerProfiles
        if !profiles.contains(where: { $0.id == editingProviderID }) {
            editingProviderID = profiles.first?.id ?? ProviderProfile.appleLocalID
        }
    }
}

#Preview("Provider Settings") {
    NavigationSplitView {
        Text("Sidebar")
    } detail: {
        ProvidersSettingsView()
            .environment(PreviewSupport.environment())
    }
    .frame(width: 820, height: 620)
}

private struct ProviderEditorView: View {
    @Binding var profile: ProviderProfile

    var body: some View {
        SettingsRow("Name") {
            TextField("Name", text: $profile.name)
                .textFieldStyle(.roundedBorder)
        }

        SettingsDivider()

        SettingsRow("Type") {
            Picker("Type", selection: $profile.kind) {
                ForEach(ProviderProfile.Kind.allCases) { kind in
                    Text(kind.displayName).tag(kind)
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .disabled(profile.isBuiltIn)
        }
    }
}

private struct AppleLocalProviderSettingsView: View {
    var body: some View {
        SettingsGroup("Apple Local") {
            SettingsRow("Engine") {
                Text("macOS Speech Recognition")
                    .foregroundStyle(.secondary)
            }

            SettingsDivider()

            SettingsRow("Network") {
                Text("Not required")
                    .foregroundStyle(.secondary)
            }

            SettingsDivider()

            SettingsRow("Preview") {
                Text("Live while speaking")
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct WhisperProviderSettingsView: View {
    @Binding var profile: ProviderProfile

    var body: some View {
        SettingsGroup("Whisper CLI") {
            SettingsRow("Binary Path") {
                HStack(spacing: 8) {
                    TextField("whisper", text: $profile.whisperBinaryPath)
                        .textFieldStyle(.roundedBorder)

                    Button("Choose") {
                        chooseFile { profile.whisperBinaryPath = $0 }
                    }
                }
            }

            SettingsDivider()

            SettingsRow("Model Path") {
                HStack(spacing: 8) {
                    TextField("model.bin", text: $profile.whisperModelPath)
                        .textFieldStyle(.roundedBorder)

                    Button("Choose") {
                        chooseFile { profile.whisperModelPath = $0 }
                    }
                }
            }

            SettingsDivider()

            SettingsRow("Extra Arguments", subtitle: "Supported placeholders: {audio}, {model}, {language}.") {
                TextField("--language {language}", text: $profile.extraArguments)
                    .textFieldStyle(.roundedBorder)
            }
        }
    }

    private func chooseFile(assign: (String) -> Void) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false

        if panel.runModal() == .OK, let url = panel.url {
            assign(url.path)
        }
    }
}

private struct HTTPProviderSettingsView: View {
    @Binding var profile: ProviderProfile
    @Binding var apiKey: String
    let saveAPIKey: () -> Void

    private let openAIModels = [
        "gpt-4o-transcribe",
        "gpt-4o-mini-transcribe",
        "whisper-1"
    ]

    var body: some View {
        SettingsGroup("HTTP API") {
            SettingsRow("Base URL") {
                TextField("https://api.openai.com", text: $profile.baseURL)
                    .textFieldStyle(.roundedBorder)
            }

            SettingsDivider()

            SettingsRow("Endpoint Path") {
                TextField("/v1/audio/transcriptions", text: $profile.endpointPath)
                    .textFieldStyle(.roundedBorder)
            }

            SettingsDivider()

            SettingsRow("Model") {
                if profile.id == ProviderProfile.openAICompatibleID {
                    Picker("Model", selection: $profile.model) {
                        ForEach(openAIModels, id: \.self) { model in
                            Text(model).tag(model)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                } else {
                    TextField("Model", text: $profile.model)
                        .textFieldStyle(.roundedBorder)
                }
            }

            SettingsDivider()

            SettingsRow("Response Path", subtitle: "JSON path for transcript text.") {
                TextField("text", text: $profile.responseTextPath)
                    .textFieldStyle(.roundedBorder)
            }

            SettingsDivider()

            SettingsRow("Auth Header") {
                TextField("Authorization", text: $profile.authorizationHeader)
                    .textFieldStyle(.roundedBorder)
            }

            SettingsDivider()

            SettingsRow("Auth Prefix") {
                TextField("Bearer", text: $profile.authorizationPrefix)
                    .textFieldStyle(.roundedBorder)
            }

            SettingsDivider()

            SettingsRow("Realtime Preview") {
                Toggle("", isOn: $profile.supportsStreaming)
                    .labelsHidden()
            }
        }

        SettingsGroup("API Key") {
            SettingsRow("Secret") {
                SecureField("API Key", text: $apiKey)
                    .textFieldStyle(.roundedBorder)
            }

            SettingsDivider()

            SettingsRow("Keychain") {
                Button {
                    saveAPIKey()
                } label: {
                    Label("Save Key", systemImage: "key")
                }
            }
        }

        SettingsGroup("System Prompt") {
            VStack(alignment: .leading, spacing: 8) {
                Text("Prompt")
                    .font(.system(size: 13))

                TextEditor(text: $profile.prompt)
                    .font(.system(size: 13))
                    .scrollContentBackground(.hidden)
                    .padding(6)
                    .frame(minHeight: 88)
                    .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(.quaternary, lineWidth: 0.5)
                    }
            }
            .padding(12)
        }
    }
}
