import Foundation

final class WhisperCLITranscriptionProvider: TranscriptionProvider {
    let id: String
    let displayName: String
    let capabilities: ProviderCapabilities = .whisperCLI

    private let profile: ProviderProfile

    init(profile: ProviderProfile) {
        self.profile = profile
        self.id = profile.id
        self.displayName = profile.name
    }

    func transcribe(_ request: TranscriptionRequest) async throws -> TranscriptionResult {
        guard !profile.whisperBinaryPath.isEmpty else {
            throw TranscriptionError.invalidConfiguration("Choose a Whisper-compatible binary first.")
        }

        let binaryURL = URL(fileURLWithPath: profile.whisperBinaryPath)
        guard FileManager.default.isExecutableFile(atPath: binaryURL.path) else {
            throw TranscriptionError.invalidConfiguration("The Whisper binary is missing or is not executable.")
        }

        if !profile.whisperModelPath.isEmpty,
           !FileManager.default.fileExists(atPath: profile.whisperModelPath) {
            throw TranscriptionError.invalidConfiguration("The Whisper model file does not exist.")
        }

        let process = Process()
        process.executableURL = binaryURL
        process.arguments = arguments(for: request)

        let stdout = Pipe()
        let stderr = Pipe()
        process.standardOutput = stdout
        process.standardError = stderr

        try process.run()
        process.waitUntilExit()

        let output = String(data: stdout.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        let errorOutput = String(data: stderr.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""

        guard process.terminationStatus == 0 else {
            throw TranscriptionError.commandFailed(errorOutput.isEmpty ? "Whisper CLI exited with status \(process.terminationStatus)." : errorOutput)
        }

        let textFile = request.audioFileURL.deletingPathExtension().appendingPathExtension("txt")
        let fileText = (try? String(contentsOf: textFile, encoding: .utf8)) ?? ""
        let transcript = (fileText.isEmpty ? output : fileText)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !transcript.isEmpty else {
            throw TranscriptionError.emptyResult
        }

        return TranscriptionResult(text: transcript, providerID: id, providerName: displayName)
    }

    private func arguments(for request: TranscriptionRequest) -> [String] {
        var arguments = tokenize(profile.extraArguments)
            .map { token in
                token
                    .replacingOccurrences(of: "{language}", with: request.language.providerCode ?? "auto")
                    .replacingOccurrences(of: "{audio}", with: request.audioFileURL.path)
                    .replacingOccurrences(of: "{model}", with: profile.whisperModelPath)
            }

        if !profile.whisperModelPath.isEmpty,
           !arguments.contains("-m"),
           !arguments.contains("--model") {
            arguments.append(contentsOf: ["-m", profile.whisperModelPath])
        }

        if !arguments.contains("-f"),
           !arguments.contains("--file"),
           !arguments.contains(request.audioFileURL.path) {
            arguments.append(contentsOf: ["-f", request.audioFileURL.path])
        }

        if !arguments.contains("-otxt"),
           !arguments.contains("--output-txt") {
            arguments.append("-otxt")
        }

        return arguments
    }

    private func tokenize(_ value: String) -> [String] {
        value
            .split(separator: " ")
            .map(String.init)
            .filter { !$0.isEmpty }
    }
}
