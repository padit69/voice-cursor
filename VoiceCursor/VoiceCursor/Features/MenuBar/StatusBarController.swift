import AppKit
import SwiftUI

@MainActor
final class StatusBarController: NSObject, NSPopoverDelegate {
    private let environment: AppEnvironment
    private let statusItem: NSStatusItem
    private let popover: NSPopover

    init(environment: AppEnvironment) {
        self.environment = environment
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        self.popover = NSPopover()

        super.init()

        configureStatusItem()
        configurePopover()
        updateStatusItem()
    }

    func closePopover() {
        popover.performClose(nil)
    }

    @objc private func togglePopover(_ sender: Any?) {
        if popover.isShown {
            closePopover()
        } else {
            showPopover()
        }
    }

    private func showPopover() {
        guard let button = statusItem.button else {
            return
        }

        popover.contentSize = preferredPopoverSize
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func configureStatusItem() {
        guard let button = statusItem.button else {
            return
        }

        button.target = self
        button.action = #selector(togglePopover(_:))
        button.sendAction(on: [.leftMouseDown, .rightMouseDown])
        button.toolTip = "VoiceCursor"
    }

    private func configurePopover() {
        popover.behavior = .transient
        popover.animates = true
        popover.delegate = self
        popover.contentSize = preferredPopoverSize
        popover.contentViewController = NSHostingController(
            rootView: MenuBarView()
                .environment(environment)
        )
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
        popover.contentSize = preferredPopoverSize
    }

    private var preferredPopoverSize: NSSize {
        var rowCount = 4
        if environment.dictationCoordinator.isRecording {
            rowCount += 1
        }
        if case .failed = environment.dictationCoordinator.state {
            rowCount += 1
        }

        let rowsHeight = CGFloat(rowCount) * 28
        let dividersHeight: CGFloat = 18
        let verticalPadding: CGFloat = 14
        let spacing = CGFloat(rowCount + 1)

        return NSSize(width: 248, height: rowsHeight + dividersHeight + verticalPadding + spacing)
    }
}
