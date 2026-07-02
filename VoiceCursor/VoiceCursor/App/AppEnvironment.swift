import AppKit
import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class AppEnvironment {
    let settingsStore: AppSettingsStore
    let keychainStore: KeychainStore
    let permissionService: PermissionService
    let dictationCoordinator: DictationCoordinator
    let floatingPanelController: FloatingMicrophonePanelController

    @ObservationIgnored
    private var statusBarController: StatusBarController?
    @ObservationIgnored
    private var settingsWindow: NSWindow?
    @ObservationIgnored
    private var homeWindow: NSWindow?
    @ObservationIgnored
    private var settingsWindowDelegate: AppWindowCloseDelegate?
    @ObservationIgnored
    private var homeWindowDelegate: AppWindowCloseDelegate?
    @ObservationIgnored
    private let previewMode: Bool
    @ObservationIgnored
    private var systemUIStarted = false

    init(previewMode: Bool = false) {
        self.previewMode = previewMode

        let settingsStore = AppSettingsStore()
        let keychainStore = KeychainStore()
        let permissionService = PermissionService()
        let providerRegistry = ProviderRegistry(keychainStore: keychainStore)
        let audioRecorder = AudioRecorder()
        let targetAppTracker = TargetAppTracker()
        let pasteService = ClipboardPasteService()

        let dictationCoordinator = DictationCoordinator(
            settingsStore: settingsStore,
            permissionService: permissionService,
            audioRecorder: audioRecorder,
            providerRegistry: providerRegistry,
            targetAppTracker: targetAppTracker,
            pasteService: pasteService
        )

        self.settingsStore = settingsStore
        self.keychainStore = keychainStore
        self.permissionService = permissionService
        self.dictationCoordinator = dictationCoordinator
        self.floatingPanelController = FloatingMicrophonePanelController(
            settingsStore: settingsStore,
            coordinator: dictationCoordinator
        )
        self.floatingPanelController.openSettings = { [weak self] in
            self?.openSettingsWindow()
        }

        settingsStore.onSettingsChanged = { [weak self] in
            self?.floatingPanelController.applyVisibility()
        }

        dictationCoordinator.onStateChanged = { [weak self] in
            self?.statusBarController?.updateStatusItem()
        }
    }

    func startSystemUI() {
        guard !previewMode, !systemUIStarted else {
            return
        }

        systemUIStarted = true
        statusBarController = StatusBarController(environment: self)
        floatingPanelController.applyVisibility()
    }

    func restartStatusItem() {
        guard !previewMode else {
            return
        }

        statusBarController = StatusBarController(environment: self)
        systemUIStarted = true
    }

    func openHomeWindow() {
        showDockIconForUserWindow()

        if homeWindow == nil {
            let delegate = AppWindowCloseDelegate(environment: self)
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 620, height: 500),
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            window.title = "VoiceCursor"
            window.center()
            window.minSize = NSSize(width: 560, height: 440)
            window.tabbingMode = .disallowed
            window.toolbarStyle = .unified
            window.delegate = delegate
            window.contentView = NSHostingView(
                rootView: HomeWindow()
                    .environment(self)
            )
            window.isReleasedWhenClosed = false
            homeWindowDelegate = delegate
            homeWindow = window
        }

        homeWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func closeMenuBarPopover() {
        statusBarController?.closePopover()
    }

    func openSettingsWindow() {
        guard !previewMode else {
            return
        }

        showDockIconForUserWindow()

        if settingsWindow == nil {
            let delegate = AppWindowCloseDelegate(environment: self)
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 820, height: 560),
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            window.title = "VoiceCursor"
            window.center()
            window.minSize = NSSize(width: 760, height: 500)
            window.tabbingMode = .disallowed
            window.toolbarStyle = .unified
            window.titlebarAppearsTransparent = false
            window.delegate = delegate
            window.contentView = NSHostingView(
                rootView: SettingsWindow()
                    .environment(self)
            )
            window.isReleasedWhenClosed = false
            settingsWindowDelegate = delegate
            settingsWindow = window
        }

        closeMenuBarPopover()
        settingsWindow?.makeKeyAndOrderFront(nil)
        settingsWindow?.orderFrontRegardless()
        NSApp.activate(ignoringOtherApps: true)
    }

    func showDockIconForUserWindow() {
        guard !previewMode else {
            return
        }

        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func hideDockIconIfNoUserWindow() {
        guard !previewMode else {
            return
        }

        if homeWindow?.isVisible == true || settingsWindow?.isVisible == true {
            return
        }

        NSApp.setActivationPolicy(.accessory)
    }

    func quit() {
        statusBarController?.closePopover()
        floatingPanelController.hide()
        NSApp.terminate(nil)
    }
}

private final class AppWindowCloseDelegate: NSObject, NSWindowDelegate {
    weak var environment: AppEnvironment?

    init(environment: AppEnvironment) {
        self.environment = environment
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        sender.orderOut(nil)
        environment?.hideDockIconIfNoUserWindow()
        return false
    }
}
