import Foundation

struct ProviderCapabilities: Equatable {
    var supportsRealtimePreview: Bool
    var requiresNetwork: Bool
    var requiresAPIKey: Bool
    var requiresLocalBinary: Bool

    static let appleLocal = ProviderCapabilities(
        supportsRealtimePreview: true,
        requiresNetwork: false,
        requiresAPIKey: false,
        requiresLocalBinary: false
    )

    static let whisperCLI = ProviderCapabilities(
        supportsRealtimePreview: false,
        requiresNetwork: false,
        requiresAPIKey: false,
        requiresLocalBinary: true
    )

    static func http(streaming: Bool) -> ProviderCapabilities {
        ProviderCapabilities(
            supportsRealtimePreview: streaming,
            requiresNetwork: true,
            requiresAPIKey: true,
            requiresLocalBinary: false
        )
    }
}
