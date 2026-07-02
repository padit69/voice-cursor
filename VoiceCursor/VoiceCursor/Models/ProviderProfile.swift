import Foundation

struct ProviderProfile: Codable, Equatable, Identifiable {
    enum Kind: String, Codable, CaseIterable, Identifiable {
        case appleLocal
        case whisperCLI
        case http

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .appleLocal:
                "Apple Local"
            case .whisperCLI:
                "Whisper CLI"
            case .http:
                "HTTP API"
            }
        }
    }

    var id: String
    var name: String
    var kind: Kind
    var isBuiltIn: Bool
    var model: String
    var baseURL: String
    var endpointPath: String
    var apiKeyAccount: String
    var authorizationHeader: String
    var authorizationPrefix: String
    var responseTextPath: String
    var prompt: String
    var supportsStreaming: Bool
    var whisperBinaryPath: String
    var whisperModelPath: String
    var extraArguments: String

    init(
        id: String,
        name: String,
        kind: Kind,
        isBuiltIn: Bool = false,
        model: String = "",
        baseURL: String = "",
        endpointPath: String = "",
        apiKeyAccount: String = "",
        authorizationHeader: String = "Authorization",
        authorizationPrefix: String = "Bearer",
        responseTextPath: String = "text",
        prompt: String = "",
        supportsStreaming: Bool = false,
        whisperBinaryPath: String = "",
        whisperModelPath: String = "",
        extraArguments: String = ""
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.isBuiltIn = isBuiltIn
        self.model = model
        self.baseURL = baseURL
        self.endpointPath = endpointPath
        self.apiKeyAccount = apiKeyAccount
        self.authorizationHeader = authorizationHeader
        self.authorizationPrefix = authorizationPrefix
        self.responseTextPath = responseTextPath
        self.prompt = prompt
        self.supportsStreaming = supportsStreaming
        self.whisperBinaryPath = whisperBinaryPath
        self.whisperModelPath = whisperModelPath
        self.extraArguments = extraArguments
    }
}

extension ProviderProfile {
    static let appleLocalID = "apple-local"
    static let openAICompatibleID = "openai-compatible"
    static let whisperCLIID = "whisper-cli"

    static var defaults: [ProviderProfile] {
        [
            ProviderProfile(
                id: appleLocalID,
                name: "Apple Local",
                kind: .appleLocal,
                isBuiltIn: true
            ),
            ProviderProfile(
                id: whisperCLIID,
                name: "Whisper CLI",
                kind: .whisperCLI,
                isBuiltIn: true,
                extraArguments: "--language {language}"
            ),
            ProviderProfile(
                id: openAICompatibleID,
                name: "OpenAI Compatible",
                kind: .http,
                isBuiltIn: true,
                model: "gpt-4o-mini-transcribe",
                baseURL: "https://api.openai.com",
                endpointPath: "/v1/audio/transcriptions",
                apiKeyAccount: "provider.openai-compatible.api-key",
                responseTextPath: "text"
            )
        ]
    }

    static func customHTTP() -> ProviderProfile {
        ProviderProfile(
            id: UUID().uuidString,
            name: "Custom HTTP Provider",
            kind: .http,
            model: "",
            baseURL: "https://",
            endpointPath: "/",
            apiKeyAccount: "provider.\(UUID().uuidString).api-key",
            responseTextPath: "text"
        )
    }

    static func customWhisperCLI() -> ProviderProfile {
        ProviderProfile(
            id: UUID().uuidString,
            name: "Whisper CLI",
            kind: .whisperCLI,
            extraArguments: "--language {language}"
        )
    }
}
