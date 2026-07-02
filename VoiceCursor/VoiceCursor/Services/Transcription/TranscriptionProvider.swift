import Foundation

protocol TranscriptionProvider {
    var id: String { get }
    var displayName: String { get }
    var capabilities: ProviderCapabilities { get }

    func transcribe(_ request: TranscriptionRequest) async throws -> TranscriptionResult
}
