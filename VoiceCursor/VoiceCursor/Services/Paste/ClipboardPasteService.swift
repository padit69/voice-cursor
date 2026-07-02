import AppKit
import Foundation

final class ClipboardPasteService {
    private let sanitizer = TerminalSafePasteSanitizer()

    func paste(
        _ text: String,
        into application: NSRunningApplication?,
        restoreClipboard: Bool,
        terminalSafePaste: Bool
    ) async throws {
        let pasteboard = NSPasteboard.general
        let previousString = pasteboard.string(forType: .string)

        let finalText: String
        if terminalSafePaste, sanitizer.shouldSanitize(for: application) {
            finalText = sanitizer.sanitize(text)
        } else {
            finalText = text
        }

        pasteboard.clearContents()
        pasteboard.setString(finalText, forType: .string)

        if #available(macOS 14.0, *) {
            application?.activate()
        } else {
            application?.activate(options: [.activateIgnoringOtherApps])
        }
        try await Task.sleep(nanoseconds: 150_000_000)
        sendCommandV()
        try await Task.sleep(nanoseconds: 300_000_000)

        if restoreClipboard {
            pasteboard.clearContents()
            if let previousString {
                pasteboard.setString(previousString, forType: .string)
            }
        }
    }

    private func sendCommandV() {
        let source = CGEventSource(stateID: .hidSystemState)
        let keyCodeForV: CGKeyCode = 9

        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: keyCodeForV, keyDown: true)
        keyDown?.flags = .maskCommand
        keyDown?.post(tap: .cghidEventTap)

        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: keyCodeForV, keyDown: false)
        keyUp?.flags = .maskCommand
        keyUp?.post(tap: .cghidEventTap)
    }
}
