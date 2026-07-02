import AppKit
import Foundation

final class TargetAppTracker {
    private(set) var targetApplication: NSRunningApplication?
    private var lastExternalApplication: NSRunningApplication?

    init() {
        setupActivationTracking()
    }

    deinit {
        NSWorkspace.shared.notificationCenter.removeObserver(self)
    }

    func captureFrontmostApplication() {
        targetApplication = currentExternalApplication()
    }

    func activateTargetApplication() {
        guard let targetApplication, !targetApplication.isTerminated else {
            return
        }

        targetApplication.activate(options: [])
    }

    private func setupActivationTracking() {
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(frontmostApplicationDidChange(_:)),
            name: NSWorkspace.didActivateApplicationNotification,
            object: nil
        )

        let current = NSWorkspace.shared.frontmostApplication
        if current?.bundleIdentifier != Bundle.main.bundleIdentifier {
            lastExternalApplication = current
        }
    }

    private func currentExternalApplication() -> NSRunningApplication? {
        let current = NSWorkspace.shared.frontmostApplication
        if current?.bundleIdentifier == Bundle.main.bundleIdentifier {
            return lastExternalApplication
        }

        return current ?? lastExternalApplication
    }

    @objc private func frontmostApplicationDidChange(_ notification: Notification) {
        guard let application = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
              application.bundleIdentifier != Bundle.main.bundleIdentifier else {
            return
        }

        lastExternalApplication = application
    }
}
