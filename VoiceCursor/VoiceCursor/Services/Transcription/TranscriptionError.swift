import Foundation

enum TranscriptionError: LocalizedError {
    case providerUnavailable(String)
    case invalidConfiguration(String)
    case emptyResult
    case commandFailed(String)
    case network(String)

    var errorDescription: String? {
        switch self {
        case let .providerUnavailable(message):
            message
        case let .invalidConfiguration(message):
            message
        case .emptyResult:
            "The provider returned an empty transcript."
        case let .commandFailed(message):
            message
        case let .network(message):
            message
        }
    }
}
