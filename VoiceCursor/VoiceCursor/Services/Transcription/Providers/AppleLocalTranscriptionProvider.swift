import Foundation
import Speech

final class AppleLocalTranscriptionProvider: TranscriptionProvider {
    let id: String
    let displayName: String
    let capabilities: ProviderCapabilities = .appleLocal

    private let profile: ProviderProfile

    init(profile: ProviderProfile) {
        self.profile = profile
        self.id = profile.id
        self.displayName = profile.name
    }

    func transcribe(_ request: TranscriptionRequest) async throws -> TranscriptionResult {
        let locale = Locale(identifier: request.language.localeIdentifier)
        guard let recognizer = SFSpeechRecognizer(locale: locale), recognizer.isAvailable else {
            throw TranscriptionError.providerUnavailable("Apple Speech is unavailable for \(request.language.displayName).")
        }

        let speechRequest = SFSpeechURLRecognitionRequest(url: request.audioFileURL)
        speechRequest.shouldReportPartialResults = false
        if recognizer.supportsOnDeviceRecognition {
            speechRequest.requiresOnDeviceRecognition = true
        }

        let text = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<String, Error>) in
            var didResume = false
            let task = recognizer.recognitionTask(with: speechRequest) { result, error in
                if didResume {
                    return
                }

                if let error {
                    didResume = true
                    continuation.resume(throwing: error)
                    return
                }

                guard let result, result.isFinal else {
                    return
                }

                let transcript = result.bestTranscription.formattedString.trimmingCharacters(in: .whitespacesAndNewlines)
                didResume = true
                if transcript.isEmpty {
                    continuation.resume(throwing: TranscriptionError.emptyResult)
                } else {
                    continuation.resume(returning: transcript)
                }
            }

            _ = task
        }

        return TranscriptionResult(text: text, providerID: id, providerName: displayName)
    }
}
