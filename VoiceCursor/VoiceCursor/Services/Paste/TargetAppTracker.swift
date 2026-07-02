import AppKit
import Foundation

final class TargetAppTracker {
    private(set) var targetApplication: NSRunningApplication?

    func captureFrontmostApplication() {
        let currentBundleIdentifier = Bundle.main.bundleIdentifier
        let frontmost = NSWorkspace.shared.frontmostApplication

        if frontmost?.bundleIdentifier == currentBundleIdentifier {
            return
        }

        targetApplication = frontmost
    }

    func activateTargetApplication() {
        if #available(macOS 14.0, *) {
            targetApplication?.activate()
        } else {
            targetApplication?.activate(options: [.activateIgnoringOtherApps])
        }
    }
}
