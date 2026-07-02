import AppKit
import Foundation

final class ClipboardPasteService {
    struct ClipboardSnapshot {
        let items: [[NSPasteboard.PasteboardType: Data]]
    }

    private let sanitizer = TerminalSafePasteSanitizer()

    func paste(
        _ text: String,
        into application: NSRunningApplication?,
        restoreClipboard: Bool,
        terminalSafePaste: Bool
    ) async throws {
        let targetApplication = resolvedTargetApplication(application)
        let finalText: String
        if terminalSafePaste, sanitizer.shouldSanitize(for: targetApplication) {
            finalText = sanitizer.sanitize(text)
        } else {
            finalText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        guard !finalText.isEmpty else {
            return
        }

        let snapshot = captureClipboard()
        let pasteboard = NSPasteboard.general

        pasteboard.clearContents()
        pasteboard.setString(finalText, forType: .string)

        if let targetApplication, !targetApplication.isTerminated {
            if #available(macOS 14.0, *) {
                targetApplication.activate()
            } else {
                targetApplication.activate(options: [.activateIgnoringOtherApps])
            }
            await waitUntilFrontmost(targetApplication, timeout: 0.8)
        }

        try await Task.sleep(nanoseconds: 120_000_000)
        try await sendCommandV()
        try await Task.sleep(nanoseconds: 700_000_000)

        if restoreClipboard {
            self.restoreClipboard(snapshot)
        }
    }

    private func sendCommandV() async throws {
        let source = CGEventSource(stateID: .combinedSessionState)
        let keyCodeForV: CGKeyCode = 9

        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: keyCodeForV, keyDown: true)
        keyDown?.flags = .maskCommand
        keyDown?.post(tap: .cghidEventTap)

        try await Task.sleep(nanoseconds: 30_000_000)

        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: keyCodeForV, keyDown: false)
        keyUp?.flags = .maskCommand
        keyUp?.post(tap: .cghidEventTap)
    }

    private func resolvedTargetApplication(_ application: NSRunningApplication?) -> NSRunningApplication? {
        if let application, !application.isTerminated {
            return application
        }

        let frontmost = NSWorkspace.shared.frontmostApplication
        if frontmost?.bundleIdentifier == Bundle.main.bundleIdentifier {
            return nil
        }

        return frontmost
    }

    private func waitUntilFrontmost(_ application: NSRunningApplication, timeout: TimeInterval) async {
        let deadline = Date().addingTimeInterval(timeout)

        while Date() < deadline {
            if NSWorkspace.shared.frontmostApplication?.processIdentifier == application.processIdentifier {
                return
            }

            try? await Task.sleep(nanoseconds: 50_000_000)
        }
    }

    private func captureClipboard() -> ClipboardSnapshot {
        let pasteboard = NSPasteboard.general
        let items: [[NSPasteboard.PasteboardType: Data]] = pasteboard.pasteboardItems?.map { item in
            var dataByType: [NSPasteboard.PasteboardType: Data] = [:]

            for type in item.types {
                if let data = item.data(forType: type) {
                    dataByType[type] = data
                }
            }

            return dataByType
        } ?? []

        return ClipboardSnapshot(items: items)
    }

    private func restoreClipboard(_ snapshot: ClipboardSnapshot) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()

        guard !snapshot.items.isEmpty else {
            return
        }

        let items = snapshot.items.map { itemData in
            let item = NSPasteboardItem()
            for (type, data) in itemData {
                item.setData(data, forType: type)
            }
            return item
        }

        pasteboard.writeObjects(items)
    }
}
