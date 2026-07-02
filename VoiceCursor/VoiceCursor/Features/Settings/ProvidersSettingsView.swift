import AppKit
import SwiftUI

struct ProvidersSettingsView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var editingProviderID: String = ProviderProfile.appleLocalID
    @State private var apiKey: String = ""

    var body: some View {
        Group {
            Section {
                Picker("Edit Provider", selection: editingProviderIDBinding) {
                    ForEach(environment.settingsStore.settings.providerProfiles) { profile in
                        Text(profile.name).tag(profile.id)
                    }
                }
                .pickerStyle(.menu)

                LabeledContent("Add Provider") {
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

                LabeledContent("Defaults") {
                    Button {
                        environment.settingsStore.resetProviderDefaults()
                        editingProviderID = ProviderProfile.appleLocalID
                        loadAPIKey()
                    } label: {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                    }
                }
            } header: {
                Text("Provider Library")
                    .settingsSectionHeader()
            } footer: {
                Text("Configure all provider profiles here. The active recording provider is selected in General.")
                    .settingsSectionFooter()
            }

            if let profileBinding {
                ProviderEditorView(profile: profileBinding)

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
                    Section {
                        Button(role: .destructive) {
                            let deletingID = profileBinding.wrappedValue.id
                            environment.settingsStore.deleteProvider(id: deletingID)
                            editingProviderID = environment.settingsStore.settings.providerProfiles.first?.id ?? ProviderProfile.appleLocalID
                            loadAPIKey()
                        } label: {
                            Label("Delete Provider", systemImage: "trash")
                        }
                    } header: {
                        Text("Danger Zone")
                            .settingsSectionHeader()
                    } footer: {
                        Text("Built-in providers cannot be deleted.")
                            .settingsSectionFooter()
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
        Form {
            ProvidersSettingsView()
                .environment(PreviewSupport.environment())
        }
        .formStyle(.grouped)
        .navigationTitle("Providers")
    }
    .frame(width: 820, height: 620)
}

private struct ProviderEditorView: View {
    @Binding var profile: ProviderProfile

    var body: some View {
        Section {
            TextField("Name", text: $profile.name)

            Picker("Type", selection: $profile.kind) {
                ForEach(ProviderProfile.Kind.allCases) { kind in
                    Text(kind.displayName).tag(kind)
                }
            }
            .pickerStyle(.menu)
            .disabled(profile.isBuiltIn)
        } header: {
            Text("Profile")
                .settingsSectionHeader()
        }
    }
}

private struct AppleLocalProviderSettingsView: View {
    var body: some View {
        Section {
            LabeledContent("Engine") {
                SettingsValueText(text: "macOS Speech Recognition")
            }
            LabeledContent("Network") {
                SettingsValueText(text: "Not required")
            }
            LabeledContent("Preview") {
                SettingsValueText(text: "Live while speaking")
            }
        } header: {
            Text("Apple Local")
                .settingsSectionHeader()
        }
    }
}

private struct WhisperProviderSettingsView: View {
    @Binding var profile: ProviderProfile

    var body: some View {
        Section {
            LabeledContent("Binary Path") {
                HStack(spacing: 8) {
                    TextField("whisper", text: $profile.whisperBinaryPath)

                    Button("Choose") {
                        chooseFile { profile.whisperBinaryPath = $0 }
                    }
                }
            }

            LabeledContent("Model Path") {
                HStack(spacing: 8) {
                    TextField("model.bin", text: $profile.whisperModelPath)

                    Button("Choose") {
                        chooseFile { profile.whisperModelPath = $0 }
                    }
                }
            }

            TextField("Extra Arguments", text: $profile.extraArguments, prompt: Text("--language {language}"))
        } header: {
            Text("Whisper CLI")
                .settingsSectionHeader()
        } footer: {
            Text("Supported placeholders: {audio}, {model}, {language}.")
                .settingsSectionFooter()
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
        Section {
            TextField("Base URL", text: $profile.baseURL, prompt: Text("https://api.openai.com"))
            TextField("Endpoint Path", text: $profile.endpointPath, prompt: Text("/v1/audio/transcriptions"))

            if profile.id == ProviderProfile.openAICompatibleID {
                Picker("Model", selection: $profile.model) {
                    ForEach(openAIModels, id: \.self) { model in
                        Text(model).tag(model)
                    }
                }
                .pickerStyle(.menu)
            } else {
                TextField("Model", text: $profile.model)
            }

            TextField("Response Path", text: $profile.responseTextPath, prompt: Text("text"))
            TextField("Auth Header", text: $profile.authorizationHeader, prompt: Text("Authorization"))
            TextField("Auth Prefix", text: $profile.authorizationPrefix, prompt: Text("Bearer"))
            Toggle("Realtime Preview", isOn: $profile.supportsStreaming)
        } header: {
            Text("HTTP API")
                .settingsSectionHeader()
        } footer: {
            Text("OpenAI and other compatible transcription APIs can share this profile type.")
                .settingsSectionFooter()
        }

        Section {
            SecureField("Secret", text: $apiKey, prompt: Text("API Key"))

            Button {
                saveAPIKey()
            } label: {
                Label("Save Key", systemImage: "key")
            }
        } header: {
            Text("API Key")
                .settingsSectionHeader()
        } footer: {
            Text("Stored in Keychain for the selected provider profile.")
                .settingsSectionFooter()
        }

        Section {
            TextEditor(text: $profile.prompt)
                .font(.system(size: 13))
                .frame(minHeight: 88)
        } header: {
            Text("System Prompt")
                .settingsSectionHeader()
        }
    }
}
