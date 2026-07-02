import AVFoundation
import Foundation
import Speech

final class AppleLiveTranscriptionSession {
    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var latestTranscript = ""
    private var onTranscript: ((String) -> Void)?

    var isRunning: Bool {
        audioEngine.isRunning || recognitionTask != nil
    }

    func start(
        language: RecognitionLanguage,
        onTranscript: @escaping (String) -> Void
    ) throws {
        cancel()

        let locale = Locale(identifier: language.localeIdentifier)
        guard let recognizer = SFSpeechRecognizer(locale: locale), recognizer.isAvailable else {
            throw TranscriptionError.providerUnavailable("Apple Speech is unavailable for \(language.displayName).")
        }

        let recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        recognitionRequest.shouldReportPartialResults = true
        if recognizer.supportsOnDeviceRecognition {
            recognitionRequest.requiresOnDeviceRecognition = true
        }

        latestTranscript = ""
        self.onTranscript = onTranscript
        self.recognitionRequest = recognitionRequest

        let inputNode = audioEngine.inputNode
        inputNode.removeTap(onBus: 0)

        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            recognitionRequest.append(buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        recognitionTask = recognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            if let result {
                let transcript = result.bestTranscription.formattedString
                    .trimmingCharacters(in: .whitespacesAndNewlines)

                guard !transcript.isEmpty else {
                    return
                }

                Task { @MainActor in
                    self?.latestTranscript = transcript
                    self?.onTranscript?(transcript)
                }
            }

            if error != nil {
                Task { @MainActor in
                    self?.stopAudioOnly()
                }
            }
        }
    }

    func stop() async throws -> String {
        stopAudioOnly()
        recognitionRequest?.endAudio()

        try? await Task.sleep(nanoseconds: 700_000_000)

        let transcript = latestTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        recognitionTask?.cancel()
        cleanup()

        guard !transcript.isEmpty else {
            throw TranscriptionError.emptyResult
        }

        return transcript
    }

    func cancel() {
        stopAudioOnly()
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        cleanup()
    }

    private func stopAudioOnly() {
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
    }

    private func cleanup() {
        recognitionRequest = nil
        recognitionTask = nil
        onTranscript = nil
    }
}
