import Foundation

final class ProviderRegistry {
    private let keychainStore: KeychainStore

    init(keychainStore: KeychainStore) {
        self.keychainStore = keychainStore
    }

    func makeProvider(for profile: ProviderProfile) -> TranscriptionProvider {
        switch profile.kind {
        case .appleLocal:
            AppleLocalTranscriptionProvider(profile: profile)
        case .whisperCLI:
            WhisperCLITranscriptionProvider(profile: profile)
        case .http:
            HTTPTranscriptionProvider(profile: profile, keychainStore: keychainStore)
        }
    }
}
