import Foundation
import Observation

@MainActor
@Observable
final class DictationCoordinator {
    private(set) var state: DictationState = .ready {
        didSet {
            onStateChanged?()
        }
    }
    private(set) var transcriptPreview: String = ""
    private(set) var lastSession: TranscriptSession?

    private let settingsStore: AppSettingsStore
    private let permissionService: PermissionService
    private let audioRecorder: AudioRecorder
    private let providerRegistry: ProviderRegistry
    private let targetAppTracker: TargetAppTracker
    private let pasteService: ClipboardPasteService
    @ObservationIgnored var onStateChanged: (() -> Void)?
    @ObservationIgnored
    private let appleLiveSession = AppleLiveTranscriptionSession()

    @ObservationIgnored
    private var activeRecordingURL: URL?

    init(
        settingsStore: AppSettingsStore,
        permissionService: PermissionService,
        audioRecorder: AudioRecorder,
        providerRegistry: ProviderRegistry,
        targetAppTracker: TargetAppTracker,
        pasteService: ClipboardPasteService
    ) {
        self.settingsStore = settingsStore
        self.permissionService = permissionService
        self.audioRecorder = audioRecorder
        self.providerRegistry = providerRegistry
        self.targetAppTracker = targetAppTracker
        self.pasteService = pasteService
    }

    var isRecording: Bool {
        state.isRecording
    }

    var primaryActionTitle: String {
        state.isRecording ? "Stop Voice" : "Start Voice"
    }

    var primaryActionSystemImage: String {
        state.isRecording ? "stop.fill" : "mic.fill"
    }

    var menuBarSystemImage: String {
        switch state {
        case .listening:
            "mic.fill"
        case .transcribing:
            "waveform"
        case .failed:
            "exclamationmark.triangle"
        default:
            "mic"
        }
    }

    func toggleRecording() {
        if state.isRecording {
            Task { await stopRecording() }
        } else if !state.isBusy {
            Task { await startRecording() }
        }
    }

    func startRecording() async {
        guard !state.isBusy else {
            return
        }

        state = .starting
        transcriptPreview = ""
        permissionService.refresh()

        if permissionService.microphoneStatus == .notDetermined {
            await permissionService.requestMicrophone()
        }

        guard permissionService.microphoneStatus == .allowed else {
            state = .failed(message: "Microphone permission is required.")
            return
        }

        let settings = settingsStore.settings
        if settings.selectedProvider.kind == .appleLocal {
            if permissionService.speechStatus == .notDetermined {
                await permissionService.requestSpeech()
            }

            guard permissionService.speechStatus == .allowed else {
                state = .failed(message: "Speech Recognition permission is required for Apple Local.")
                return
            }
        }

        targetAppTracker.captureFrontmostApplication()

        do {
            if settings.selectedProvider.kind == .appleLocal {
                try appleLiveSession.start(language: settings.recognitionLanguage) { [weak self] transcript in
                    self?.transcriptPreview = transcript
                }
            } else {
                activeRecordingURL = try audioRecorder.startRecording()
            }
            state = .listening(startedAt: Date())
        } catch {
            state = .failed(message: error.localizedDescription)
        }
    }

    func stopRecording() async {
        guard state.isRecording else {
            return
        }

        let settings = settingsStore.settings
        let profile = settings.selectedProvider
        let provider = providerRegistry.makeProvider(for: profile)
        state = .transcribing(providerName: provider.displayName)

        if profile.kind == .appleLocal {
            do {
                let text = try await appleLiveSession.stop()
                try await finishTranscript(
                    text,
                    providerID: profile.id,
                    providerName: profile.name,
                    settings: settings
                )
                state = .ready
            } catch {
                state = .failed(message: error.localizedDescription)
            }
            return
        }

        let audioURL: URL
        do {
            audioURL = try audioRecorder.stopRecording()
            activeRecordingURL = nil
        } catch {
            state = .failed(message: error.localizedDescription)
            return
        }

        do {
            let request = TranscriptionRequest(
                audioFileURL: audioURL,
                language: settings.recognitionLanguage,
                prompt: profile.prompt
            )
            let result = try await provider.transcribe(request)
            let text = result.text.trimmingCharacters(in: .whitespacesAndNewlines)
            try await finishTranscript(
                text,
                providerID: result.providerID,
                providerName: result.providerName,
                settings: settings
            )
            state = .ready
        } catch {
            state = .failed(message: error.localizedDescription)
        }

        try? FileManager.default.removeItem(at: audioURL)
    }

    func cancelRecording() {
        guard state.isRecording || activeRecordingURL != nil else {
            return
        }

        audioRecorder.stopAndDiscard()
        appleLiveSession.cancel()
        activeRecordingURL = nil
        transcriptPreview = ""
        state = .canceled

        Task {
            try? await Task.sleep(nanoseconds: 900_000_000)
            if case .canceled = state {
                state = .ready
            }
        }
    }

    func clearError() {
        if case .failed = state {
            state = .ready
        }
    }

    private func finishTranscript(
        _ text: String,
        providerID: String,
        providerName: String,
        settings: AppSettings
    ) async throws {
        let finalText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !finalText.isEmpty else {
            throw TranscriptionError.emptyResult
        }

        transcriptPreview = finalText
        lastSession = TranscriptSession(
            providerName: providerName,
            language: settings.recognitionLanguage,
            text: finalText
        )

        guard settings.autoPasteTranscript else {
            return
        }

        permissionService.refresh()
        guard permissionService.accessibilityStatus == .allowed else {
            throw TranscriptionError.invalidConfiguration("Accessibility permission is required to paste into the target app. Open VoiceCursor Settings > Permissions, allow Accessibility, then click Refresh Status.")
        }

        try await pasteService.paste(
            finalText,
            into: targetAppTracker.targetApplication,
            restoreClipboard: true,
            terminalSafePaste: settings.terminalSafePaste
        )
    }
}
