import Foundation

@MainActor
enum PreviewSupport {
    static func environment() -> AppEnvironment {
        let environment = AppEnvironment(previewMode: true)
        environment.settingsStore.settings.autoPasteTranscript = false
        environment.settingsStore.settings.floatingMicrophoneEnabled = false
        return environment
    }
}
