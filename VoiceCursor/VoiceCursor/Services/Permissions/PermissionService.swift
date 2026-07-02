import ApplicationServices
import AVFoundation
import Foundation
import Observation
import Speech

enum PermissionStatus: String, Equatable {
    case allowed
    case denied
    case notDetermined
    case restricted
    case unknown

    var displayName: String {
        switch self {
        case .allowed:
            "Allowed"
        case .denied:
            "Denied"
        case .notDetermined:
            "Not Asked"
        case .restricted:
            "Restricted"
        case .unknown:
            "Unknown"
        }
    }
}

@MainActor
@Observable
final class PermissionService {
    private(set) var microphoneStatus: PermissionStatus = .unknown
    private(set) var speechStatus: PermissionStatus = .unknown
    private(set) var accessibilityStatus: PermissionStatus = .unknown

    @ObservationIgnored
    private var lastMicrophonePromptAt: Date?
    @ObservationIgnored
    private var lastSpeechPromptAt: Date?
    @ObservationIgnored
    private var lastAccessibilityPromptAt: Date?
    @ObservationIgnored
    private let permissionPromptCooldown: TimeInterval = 60

    init() {
        refresh()
    }

    func refresh() {
        microphoneStatus = mapMicrophoneStatus(AVCaptureDevice.authorizationStatus(for: .audio))
        speechStatus = mapSpeechStatus(SFSpeechRecognizer.authorizationStatus())
        accessibilityStatus = isAccessibilityTrusted(prompt: false) ? .allowed : .denied
    }

    func requestMicrophone() async {
        refresh()
        guard microphoneStatus == .notDetermined else {
            return
        }
        guard canShowPrompt(lastPromptAt: lastMicrophonePromptAt) else {
            scheduleDelayedRefresh()
            return
        }

        lastMicrophonePromptAt = Date()
        _ = await withCheckedContinuation { continuation in
            AVCaptureDevice.requestAccess(for: .audio) { granted in
                continuation.resume(returning: granted)
            }
        }
        refresh()
        scheduleDelayedRefresh()
    }

    func requestSpeech() async {
        refresh()
        guard speechStatus == .notDetermined else {
            return
        }
        guard canShowPrompt(lastPromptAt: lastSpeechPromptAt) else {
            scheduleDelayedRefresh()
            return
        }

        lastSpeechPromptAt = Date()
        _ = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
        refresh()
        scheduleDelayedRefresh()
    }

    func requestAccessibility() {
        refresh()
        guard accessibilityStatus != .allowed else {
            return
        }

        let now = Date()
        if let lastAccessibilityPromptAt,
           now.timeIntervalSince(lastAccessibilityPromptAt) < permissionPromptCooldown {
            return
        }

        lastAccessibilityPromptAt = now
        _ = isAccessibilityTrusted(prompt: true)
        scheduleDelayedRefresh()
    }

    private func canShowPrompt(lastPromptAt: Date?) -> Bool {
        guard let lastPromptAt else {
            return true
        }

        return Date().timeIntervalSince(lastPromptAt) >= permissionPromptCooldown
    }

    private func isAccessibilityTrusted(prompt: Bool) -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    private func scheduleDelayedRefresh() {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            refresh()
        }
    }

    private func mapMicrophoneStatus(_ status: AVAuthorizationStatus) -> PermissionStatus {
        switch status {
        case .authorized:
            .allowed
        case .denied:
            .denied
        case .notDetermined:
            .notDetermined
        case .restricted:
            .restricted
        @unknown default:
            .unknown
        }
    }

    private func mapSpeechStatus(_ status: SFSpeechRecognizerAuthorizationStatus) -> PermissionStatus {
        switch status {
        case .authorized:
            .allowed
        case .denied:
            .denied
        case .notDetermined:
            .notDetermined
        case .restricted:
            .restricted
        @unknown default:
            .unknown
        }
    }
}
