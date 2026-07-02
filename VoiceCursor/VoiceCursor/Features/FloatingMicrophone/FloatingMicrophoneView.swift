import SwiftUI

struct FloatingMicrophoneView: View {
    let coordinator: DictationCoordinator
    let settingsStore: AppSettingsStore
    let openSettings: () -> Void

    let onDragChanged: (CGSize) -> Void
    let onDragEnded: (CGSize) -> Void

    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 8) {
                Button {
                    coordinator.toggleRecording()
                } label: {
                    Image(systemName: coordinator.primaryActionSystemImage)
                        .font(.system(size: 20, weight: .semibold))
                        .frame(width: 48, height: 48)
                        .foregroundStyle(.white)
                        .background(actionTint, in: Circle())
                }
                .buttonStyle(.plain)
                .help(coordinator.primaryActionTitle)

                VStack(spacing: 2) {
                    Text(coordinator.state.displayName)
                        .font(.system(size: 12, weight: .semibold))
                        .lineLimit(1)

                    Text(previewText)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: 180)
                }
            }

            HStack(spacing: 6) {
                utilityButton(systemImage: "xmark", help: "Hide floating microphone") {
                    settingsStore.settings.floatingMicrophoneEnabled = false
                }

                utilityButton(systemImage: "gearshape", help: "Settings") {
                    openSettings()
                }

                Spacer()

                if coordinator.isRecording {
                    utilityButton(systemImage: "stop.fill", help: "Cancel without pasting") {
                        coordinator.cancelRecording()
                    }
                }
            }
        }
        .padding(10)
        .frame(width: 220, height: 116)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(.quaternary, lineWidth: 0.5)
        }
        .gesture(
            DragGesture(minimumDistance: 2)
                .onChanged { value in
                    onDragChanged(value.translation)
                }
                .onEnded { value in
                    onDragEnded(value.translation)
                }
        )
    }

    private var previewText: String {
        if !coordinator.transcriptPreview.isEmpty {
            coordinator.transcriptPreview
        } else {
            coordinator.state.detailText
        }
    }

    private var actionTint: Color {
        coordinator.isRecording ? .red : .accentColor
    }

    private func utilityButton(systemImage: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 10, weight: .semibold))
                .frame(width: 22, height: 22)
                .foregroundStyle(.secondary)
                .background(.thinMaterial, in: Circle())
        }
        .buttonStyle(.plain)
        .help(help)
    }
}

#Preview("Floating Microphone") {
    let environment = PreviewSupport.environment()
        FloatingMicrophoneView(
            coordinator: environment.dictationCoordinator,
            settingsStore: environment.settingsStore,
            openSettings: {},
            onDragChanged: { _ in },
            onDragEnded: { _ in }
        )
    .padding(40)
}
