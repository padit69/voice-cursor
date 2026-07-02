import AppKit
import Foundation

struct TerminalSafePasteSanitizer {
    private let terminalBundleIdentifiers: Set<String> = [
        "com.apple.Terminal",
        "com.googlecode.iterm2",
        "dev.warp.Warp-Stable",
        "dev.warp.Warp",
        "com.microsoft.VSCode",
        "com.todesktop.230313mzl4w4u92",
        "com.cursor.Cursor",
        "org.alacritty",
        "net.kovidgoyal.kitty",
        "co.zeit.hyper"
    ]

    func shouldSanitize(for application: NSRunningApplication?) -> Bool {
        guard let bundleIdentifier = application?.bundleIdentifier else {
            return false
        }
        return terminalBundleIdentifiers.contains(bundleIdentifier)
    }

    func sanitize(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { line in
                line
                    .replacingOccurrences(of: "\u{001B}", with: "")
                    .trimmingCharacters(in: .whitespaces)
            }
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
