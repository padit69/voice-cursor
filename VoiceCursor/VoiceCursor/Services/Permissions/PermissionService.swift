import ApplicationServices
import AppKit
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
    private let defaults: UserDefaults
    @ObservationIgnored
    private let permissionPromptCooldown: TimeInterval = 60 * 60
    @ObservationIgnored
    private let lastMicrophonePromptKey = "VoiceCursor.PermissionPrompt.LastMicrophone"
    @ObservationIgnored
    private let lastSpeechPromptKey = "VoiceCursor.PermissionPrompt.LastSpeech"
    @ObservationIgnored
    private let lastAccessibilityPromptKey = "VoiceCursor.PermissionPrompt.LastAccessibility"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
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
        guard canShowPrompt(forKey: lastMicrophonePromptKey) else {
            scheduleDelayedRefresh()
            return
        }

        markPromptShown(forKey: lastMicrophonePromptKey)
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
        guard canShowPrompt(forKey: lastSpeechPromptKey) else {
            scheduleDelayedRefresh()
            return
        }

        markPromptShown(forKey: lastSpeechPromptKey)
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

        guard canShowPrompt(forKey: lastAccessibilityPromptKey) else {
            openPrivacyAccessibilitySettings()
            scheduleDelayedRefresh()
            return
        }

        markPromptShown(forKey: lastAccessibilityPromptKey)
        openPrivacyAccessibilitySettings()
        scheduleDelayedRefresh()
    }

    private func canShowPrompt(forKey key: String) -> Bool {
        guard let lastPromptAt = defaults.object(forKey: key) as? Date else {
            return true
        }

        return Date().timeIntervalSince(lastPromptAt) >= permissionPromptCooldown
    }

    private func markPromptShown(forKey key: String) {
        defaults.set(Date(), forKey: key)
    }

    private func isAccessibilityTrusted(prompt: Bool) -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    private func openPrivacyAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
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
