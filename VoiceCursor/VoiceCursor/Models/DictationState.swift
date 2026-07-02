import Foundation

enum DictationState: Equatable {
    case ready
    case starting
    case listening(startedAt: Date)
    case transcribing(providerName: String)
    case canceled
    case failed(message: String)

    var displayName: String {
        switch self {
        case .ready:
            "Ready"
        case .starting:
            "Starting"
        case .listening:
            "Listening"
        case .transcribing:
            "Transcribing"
        case .canceled:
            "Canceled"
        case .failed:
            "Error"
        }
    }

    var detailText: String {
        switch self {
        case .ready:
            "Ready to record"
        case .starting:
            "Preparing microphone"
        case .listening:
            "Recording audio"
        case let .transcribing(providerName):
            "Using \(providerName)"
        case .canceled:
            "Recording canceled"
        case let .failed(message):
            message
        }
    }

    var isRecording: Bool {
        if case .listening = self {
            true
        } else {
            false
        }
    }

    var isBusy: Bool {
        switch self {
        case .starting, .listening, .transcribing:
            true
        case .ready, .canceled, .failed:
            false
        }
    }
}
