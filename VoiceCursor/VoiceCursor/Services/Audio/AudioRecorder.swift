import AVFoundation
import Foundation

final class AudioRecorder: NSObject, AVAudioRecorderDelegate {
    private var recorder: AVAudioRecorder?
    private var currentFileURL: URL?

    var isRecording: Bool {
        recorder?.isRecording == true
    }

    func startRecording() throws -> URL {
        stopAndDiscard()

        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("VoiceCursor-\(UUID().uuidString)")
            .appendingPathExtension("wav")

        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: 16_000,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false
        ]

        let recorder = try AVAudioRecorder(url: fileURL, settings: settings)
        recorder.delegate = self
        recorder.prepareToRecord()

        guard recorder.record() else {
            throw AudioRecorderError.couldNotStart
        }

        self.recorder = recorder
        self.currentFileURL = fileURL
        return fileURL
    }

    func stopRecording() throws -> URL {
        guard let recorder, let currentFileURL else {
            throw AudioRecorderError.notRecording
        }

        recorder.stop()
        self.recorder = nil
        self.currentFileURL = nil

        return currentFileURL
    }

    func stopAndDiscard() {
        recorder?.stop()

        if let currentFileURL {
            try? FileManager.default.removeItem(at: currentFileURL)
        }

        recorder = nil
        currentFileURL = nil
    }
}

enum AudioRecorderError: LocalizedError {
    case couldNotStart
    case notRecording

    var errorDescription: String? {
        switch self {
        case .couldNotStart:
            "Could not start microphone recording."
        case .notRecording:
            "No active recording session."
        }
    }
}
