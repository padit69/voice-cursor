import Foundation

enum RecognitionLanguage: String, CaseIterable, Codable, Identifiable {
    case automatic
    case vietnamese
    case english

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .automatic:
            "Auto / Mixed"
        case .vietnamese:
            "Vietnamese"
        case .english:
            "English"
        }
    }

    var localeIdentifier: String {
        switch self {
        case .automatic:
            Locale.current.identifier
        case .vietnamese:
            "vi-VN"
        case .english:
            "en-US"
        }
    }

    var providerCode: String? {
        switch self {
        case .automatic:
            nil
        case .vietnamese:
            "vi"
        case .english:
            "en"
        }
    }
}
