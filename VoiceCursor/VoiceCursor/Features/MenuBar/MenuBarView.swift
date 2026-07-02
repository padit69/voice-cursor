import SwiftUI

struct MenuBarView: View {
    @Environment(AppEnvironment.self) private var environment

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            menuItems
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .frame(width: 248)
    }

    private var menuItems: some View {
        VStack(spacing: 1) {
            MenuLine(
                title: environment.dictationCoordinator.isRecording ? "Stop Recording" : "Start Recording",
                systemImage: environment.dictationCoordinator.primaryActionSystemImage,
                shortcut: "Return",
                tint: environment.dictationCoordinator.isRecording ? .red : .accentColor
            ) {
                environment.dictationCoordinator.toggleRecording()
            }
            .keyboardShortcut(.return, modifiers: [])

            if environment.dictationCoordinator.isRecording {
                MenuLine(title: "Cancel Recording", systemImage: "xmark", tint: .red) {
                    environment.dictationCoordinator.cancelRecording()
                }
            }

            if case .failed = environment.dictationCoordinator.state {
                MenuLine(title: "Clear Error", systemImage: "checkmark", tint: .secondary) {
                    environment.dictationCoordinator.clearError()
                }
            }

            MenuDivider()

            MenuLine(
                title: environment.settingsStore.settings.floatingMicrophoneEnabled ? "Hide Floating Mic" : "Show Floating Mic",
                systemImage: environment.settingsStore.settings.floatingMicrophoneEnabled ? "mic.slash" : "mic",
                tint: .secondary
            ) {
                environment.settingsStore.settings.floatingMicrophoneEnabled.toggle()
            }

            SettingsLink {
                MenuLineContent(title: "Settings", systemImage: "gearshape", shortcut: "⌘,", tint: .secondary)
            }
            .buttonStyle(SettingsLinkActivationButtonStyle {
                environment.prepareForSettingsLinkActivation()
            })
            .keyboardShortcut(",", modifiers: .command)

            MenuDivider()

            MenuLine(title: "Quit VoiceCursor", systemImage: "power", shortcut: "⌘Q", tint: .secondary) {
                environment.quit()
            }
            .keyboardShortcut("q", modifiers: .command)
        }
    }
}

private struct MenuLine: View {
    let title: String
    let systemImage: String
    var shortcut: String?
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            MenuLineContent(title: title, systemImage: systemImage, shortcut: shortcut, tint: tint)
        }
        .buttonStyle(.plain)
    }
}

private struct MenuLineContent: View {
    let title: String
    let systemImage: String
    var shortcut: String?
    let tint: Color
    @State private var isHovered = false

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(tint)
                .frame(width: 18)

            Text(title)
                .font(.system(size: 13))
                .foregroundStyle(.primary)
                .lineLimit(1)

            Spacer()

            if let shortcut {
                Text(shortcut)
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, 7)
        .frame(height: 28)
        .background {
            if isHovered {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(.quinary)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
        .onHover { isHovered = $0 }
    }
}

private struct MenuDivider: View {
    var body: some View {
        Divider()
            .padding(.vertical, 4)
            .padding(.leading, 33)
    }
}

struct SettingsLinkActivationButtonStyle: ButtonStyle {
    let prepare: () -> Void

    init(prepare: @escaping () -> Void) {
        self.prepare = prepare
    }

    func makeBody(configuration: Configuration) -> some View {
        SettingsLinkActivationButtonBody(configuration: configuration, prepare: prepare)
    }
}

private struct SettingsLinkActivationButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let prepare: () -> Void
    @State private var handledPress = false

    var body: some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, isPressed in
                if isPressed, !handledPress {
                    handledPress = true
                    prepare()
                } else if !isPressed {
                    handledPress = false
                }
            }
    }
}

#Preview("Menu Bar") {
    MenuBarView()
        .environment(PreviewSupport.environment())
}
