import AppKit
import Combine
import SwiftUI

@MainActor
final class FloatingMicrophonePanelController {
    private let settingsStore: AppSettingsStore
    private let coordinator: DictationCoordinator
    var prepareForSettingsLinkActivation: () -> Void = {}
    private var panel: NSPanel?
    private var dragStartOrigin: CGPoint?

    private let panelSize = CGSize(width: 240, height: 132)

    init(settingsStore: AppSettingsStore, coordinator: DictationCoordinator) {
        self.settingsStore = settingsStore
        self.coordinator = coordinator
    }

    func applyVisibility() {
        if settingsStore.settings.floatingMicrophoneEnabled {
            show()
        } else {
            hide()
        }
    }

    func show() {
        if panel == nil {
            panel = makePanel()
        }

        guard let panel else {
            return
        }

        if !panel.isVisible {
            panel.orderFrontRegardless()
        }
    }

    func hide() {
        panel?.orderOut(nil)
    }

    private func makePanel() -> NSPanel {
        let origin = clampedOrigin(settingsStore.settings.floatingMicrophonePosition.cgPoint)
        let panel = NSPanel(
            contentRect: NSRect(origin: origin, size: panelSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.isMovableByWindowBackground = false

        panel.contentView = NSHostingView(
            rootView: FloatingMicrophoneView(
                coordinator: coordinator,
                settingsStore: settingsStore,
                prepareForSettingsLinkActivation: prepareForSettingsLinkActivation,
                onDragChanged: { [weak self] translation in
                    self?.dragChanged(translation: translation)
                },
                onDragEnded: { [weak self] translation in
                    self?.dragEnded(translation: translation)
                }
            )
        )

        return panel
    }

    private func dragChanged(translation: CGSize) {
        guard let panel else {
            return
        }

        if dragStartOrigin == nil {
            dragStartOrigin = panel.frame.origin
        }

        guard let dragStartOrigin else {
            return
        }

        let nextOrigin = CGPoint(
            x: dragStartOrigin.x + translation.width,
            y: dragStartOrigin.y - translation.height
        )
        panel.setFrameOrigin(clampedOrigin(nextOrigin))
    }

    private func dragEnded(translation: CGSize) {
        dragChanged(translation: translation)

        if let origin = panel?.frame.origin {
            settingsStore.settings.floatingMicrophonePosition = CodablePoint(origin)
        }

        dragStartOrigin = nil
    }

    private func clampedOrigin(_ origin: CGPoint) -> CGPoint {
        guard let screenFrame = NSScreen.main?.visibleFrame else {
            return origin
        }

        let x = min(max(origin.x, screenFrame.minX + 12), screenFrame.maxX - panelSize.width - 12)
        let y = min(max(origin.y, screenFrame.minY + 12), screenFrame.maxY - panelSize.height - 12)
        return CGPoint(x: x, y: y)
    }
}
