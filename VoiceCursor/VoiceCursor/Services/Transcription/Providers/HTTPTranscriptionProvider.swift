import Foundation

final class HTTPTranscriptionProvider: TranscriptionProvider {
    let id: String
    let displayName: String
    let capabilities: ProviderCapabilities

    private let profile: ProviderProfile
    private let keychainStore: KeychainStore

    init(profile: ProviderProfile, keychainStore: KeychainStore) {
        self.profile = profile
        self.keychainStore = keychainStore
        self.id = profile.id
        self.displayName = profile.name
        self.capabilities = .http(streaming: profile.supportsStreaming)
    }

    func transcribe(_ request: TranscriptionRequest) async throws -> TranscriptionResult {
        guard let url = endpointURL else {
            throw TranscriptionError.invalidConfiguration("Provider endpoint URL is invalid.")
        }

        let apiKey = keychainStore.secret(account: profile.apiKeyAccount).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !apiKey.isEmpty else {
            throw TranscriptionError.invalidConfiguration("Add an API key for \(profile.name).")
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"

        let boundary = "VoiceCursor-\(UUID().uuidString)"
        urlRequest.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("\(profile.authorizationPrefix) \(apiKey)", forHTTPHeaderField: profile.authorizationHeader)

        urlRequest.httpBody = try multipartBody(boundary: boundary, request: request)

        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw TranscriptionError.network("Provider did not return an HTTP response.")
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            let responseText = String(data: data, encoding: .utf8) ?? "HTTP \(httpResponse.statusCode)"
            throw TranscriptionError.network(responseText)
        }

        let transcript = try parseTranscript(from: data).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !transcript.isEmpty else {
            throw TranscriptionError.emptyResult
        }

        return TranscriptionResult(text: transcript, providerID: id, providerName: displayName)
    }

    private var endpointURL: URL? {
        guard let baseURL = URL(string: profile.baseURL) else {
            return nil
        }
        return URL(string: profile.endpointPath, relativeTo: baseURL)?.absoluteURL
    }

    private func multipartBody(boundary: String, request: TranscriptionRequest) throws -> Data {
        var body = Data()

        body.appendFormField(name: "model", value: profile.model, boundary: boundary)

        if let language = request.language.providerCode {
            body.appendFormField(name: "language", value: language, boundary: boundary)
        }

        let prompt = request.prompt.isEmpty ? profile.prompt : request.prompt
        if !prompt.isEmpty {
            body.appendFormField(name: "prompt", value: prompt, boundary: boundary)
        }

        let audioData = try Data(contentsOf: request.audioFileURL)
        body.appendFileField(
            name: "file",
            filename: request.audioFileURL.lastPathComponent,
            mimeType: "audio/wav",
            data: audioData,
            boundary: boundary
        )

        body.appendString("--\(boundary)--\r\n")
        return body
    }

    private func parseTranscript(from data: Data) throws -> String {
        if profile.responseTextPath.isEmpty {
            return String(data: data, encoding: .utf8) ?? ""
        }

        let object = try JSONSerialization.jsonObject(with: data)
        var current: Any? = object

        for key in profile.responseTextPath.split(separator: ".").map(String.init) {
            if let dictionary = current as? [String: Any] {
                current = dictionary[key]
            } else if let array = current as? [Any], let index = Int(key), array.indices.contains(index) {
                current = array[index]
            } else {
                current = nil
                break
            }
        }

        if let string = current as? String {
            return string
        }

        throw TranscriptionError.invalidConfiguration("Could not read transcript at response path '\(profile.responseTextPath)'.")
    }
}

private extension Data {
    mutating func appendString(_ string: String) {
        append(Data(string.utf8))
    }

    mutating func appendFormField(name: String, value: String, boundary: String) {
        guard !value.isEmpty else {
            return
        }

        appendString("--\(boundary)\r\n")
        appendString("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n")
        appendString("\(value)\r\n")
    }

    mutating func appendFileField(name: String, filename: String, mimeType: String, data: Data, boundary: String) {
        appendString("--\(boundary)\r\n")
        appendString("Content-Disposition: form-data; name=\"\(name)\"; filename=\"\(filename)\"\r\n")
        appendString("Content-Type: \(mimeType)\r\n\r\n")
        append(data)
        appendString("\r\n")
    }
}
