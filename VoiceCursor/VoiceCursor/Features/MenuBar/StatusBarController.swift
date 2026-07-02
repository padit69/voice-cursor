import AppKit
import SwiftUI

@MainActor
final class StatusBarController: NSObject, NSMenuDelegate {
    private let environment: AppEnvironment
    private let statusItem: NSStatusItem
    private let menu = NSMenu()

    init(environment: AppEnvironment) {
        self.environment = environment
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        super.init()

        configureStatusItem()
        rebuildMenu()
        updateStatusItem()
    }

    func closePopover() {
        menu.cancelTracking()
    }

    func updateStatusItem() {
        guard let button = statusItem.button else {
            return
        }

        button.image = NSImage(
            systemSymbolName: environment.dictationCoordinator.menuBarSystemImage,
            accessibilityDescription: environment.dictationCoordinator.state.displayName
        )
        button.image?.isTemplate = true
        rebuildMenu()
    }

    func menuWillOpen(_ menu: NSMenu) {
        rebuildMenu()
    }

    private func configureStatusItem() {
        guard let button = statusItem.button else {
            return
        }

        button.toolTip = "VoiceCursor"
        menu.delegate = self
        statusItem.menu = menu
    }

    private func rebuildMenu() {
        menu.removeAllItems()

        let primaryTitle = environment.dictationCoordinator.isRecording ? "Stop Recording" : "Start Recording"
        menu.addItem(menuItem(
            title: primaryTitle,
            systemImage: environment.dictationCoordinator.primaryActionSystemImage,
            action: #selector(toggleRecording)
        ))

        if environment.dictationCoordinator.isRecording {
            menu.addItem(menuItem(
                title: "Cancel Recording",
                systemImage: "xmark",
                action: #selector(cancelRecording)
            ))
        }

        if case .failed = environment.dictationCoordinator.state {
            menu.addItem(menuItem(
                title: "Clear Error",
                systemImage: "checkmark",
                action: #selector(clearError)
            ))
        }

        menu.addItem(.separator())

        let floatingTitle = environment.settingsStore.settings.floatingMicrophoneEnabled
            ? "Hide Floating Microphone"
            : "Show Floating Microphone"
        let floatingImage = environment.settingsStore.settings.floatingMicrophoneEnabled ? "mic.slash" : "mic"
        menu.addItem(menuItem(
            title: floatingTitle,
            systemImage: floatingImage,
            action: #selector(toggleFloatingMicrophone)
        ))

        menu.addItem(menuItem(
            title: "Open Settings",
            systemImage: "gearshape",
            action: #selector(openSettings),
            keyEquivalent: ","
        ))

        menu.addItem(.separator())

        menu.addItem(menuItem(
            title: "Quit VoiceCursor",
            systemImage: "power",
            action: #selector(quit),
            keyEquivalent: "q"
        ))
    }

    private func menuItem(
        title: String,
        systemImage: String,
        action: Selector,
        keyEquivalent: String = ""
    ) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: keyEquivalent)
        item.target = self

        if let image = NSImage(systemSymbolName: systemImage, accessibilityDescription: title) {
            image.isTemplate = true
            item.image = image
        }

        if keyEquivalent == "," || keyEquivalent == "q" {
            item.keyEquivalentModifierMask = .command
        }

        return item
    }

    @objc private func toggleRecording() {
        environment.dictationCoordinator.toggleRecording()
    }

    @objc private func cancelRecording() {
        environment.dictationCoordinator.cancelRecording()
    }

    @objc private func clearError() {
        environment.dictationCoordinator.clearError()
    }

    @objc private func toggleFloatingMicrophone() {
        environment.settingsStore.settings.floatingMicrophoneEnabled.toggle()
        rebuildMenu()
    }

    @objc private func openSettings() {
        environment.openSettingsWindow()
    }

    @objc private func quit() {
        environment.quit()
    }
}
