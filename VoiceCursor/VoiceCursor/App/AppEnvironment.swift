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
    private var homeWindow: NSWindow?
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
        self.floatingPanelController.prepareForSettingsLinkActivation = { [weak self] in
            self?.prepareForSettingsLinkActivation()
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
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 620, height: 500),
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            window.title = "VoiceCursor"
            window.center()
            window.contentView = NSHostingView(
                rootView: HomeWindow()
                    .environment(self)
            )
            window.isReleasedWhenClosed = false
            homeWindow = window
        }

        homeWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func closeMenuBarPopover() {
        statusBarController?.closePopover()
    }

    func prepareForSettingsLinkActivation() {
        guard !previewMode else {
            return
        }

        showDockIconForUserWindow()

        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 250_000_000)
            closeMenuBarPopover()
        }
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

        if homeWindow?.isVisible == true {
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
