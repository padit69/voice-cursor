import AppKit
import Foundation

struct TerminalSafePasteSanitizer {
    private let terminalBundleIdentifiers: Set<String> = [
        "com.apple.terminal",
        "com.googlecode.iterm2",
        "dev.warp.warp-stable",
        "dev.warp.warp",
        "com.microsoft.vscode",
        "com.todesktop.230313mzl4w4u92",
        "org.alacritty",
        "net.kovidgoyal.kitty",
        "co.zeit.hyper"
    ]

    func shouldSanitize(for application: NSRunningApplication?) -> Bool {
        let bundleIdentifier = application?.bundleIdentifier?.lowercased() ?? ""
        let name = application?.localizedName?.lowercased() ?? ""

        if terminalBundleIdentifiers.contains(bundleIdentifier) {
            return true
        }

        return name.contains("terminal")
            || name.contains("iterm")
            || name.contains("warp")
            || name.contains("alacritty")
            || name.contains("kitty")
            || name == "cursor"
            || name == "visual studio code"
    }

    func sanitize(_ text: String) -> String {
        var output = text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")

        while output.contains("\n\n") {
            output = output.replacingOccurrences(of: "\n\n", with: "\n")
        }

        output = output
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { line in
                line
                    .replacingOccurrences(of: "\u{001B}", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            }
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        return output.trimmingCharacters(in: CharacterSet(charactersIn: ".。"))
    }
}
