import SwiftUI

struct FloatingMicrophoneView: View {
    let coordinator: DictationCoordinator
    let settingsStore: AppSettingsStore
    let prepareForSettingsLinkActivation: () -> Void

    let onDragChanged: (CGSize) -> Void
    let onDragEnded: (CGSize) -> Void

    var body: some View {
        
        VStack(spacing: 10) {
            ZStack(alignment: .top) {
                HStack(spacing: 10) {
                    Button {
                        coordinator.toggleRecording()
                    } label: {
                        Image(systemName: coordinator.primaryActionSystemImage)
                            .font(.system(size: 22, weight: .semibold))
                            .frame(width: 54, height: 54)
                            .foregroundStyle(.white)
                            .background(coordinator.isRecording ? Color.red : Color.accentColor)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help(coordinator.primaryActionTitle)
                }
                
                HStack {
                    Button {
                        settingsStore.settings.floatingMicrophoneEnabled = false
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .bold))
                            .frame(width: 22, height: 22)
                            .foregroundStyle(.secondary)
                            .background(.regularMaterial)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help("Hide floating microphone")

                    SettingsLink {
                        Image(systemName: "gearshape")
                            .font(.system(size: 11, weight: .semibold))
                            .frame(width: 22, height: 22)
                            .foregroundStyle(.secondary)
                            .background(.regularMaterial)
                            .clipShape(Circle())
                    }
                    .buttonStyle(SettingsLinkActivationButtonStyle {
                        prepareForSettingsLinkActivation()
                    })
                    .help("Settings")

                    Spacer()
                    
                    if coordinator.isRecording {
                        Button {
                            coordinator.cancelRecording()
                        } label: {
                            Image(systemName: "delete.right.fill")
                                .font(.system(size: 12, weight: .bold))
                                .frame(width: 26, height: 26)
                                .foregroundStyle(.secondary)
                                .background(.regularMaterial)
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .help("Cancel without pasting")
                    } else {
                        Color.clear
                            .frame(width: 26, height: 26)
                    }
                }
            }
        
            VStack(spacing: 3) {
                Text(coordinator.state.displayName)
                    .font(.system(size: 12, weight: .semibold))
                    .lineLimit(1)

                Text(previewText)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 190)
            }
        }
        .padding(12)
        .frame(width: 240, height: 132)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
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
}

#Preview("Floating Microphone") {
    let environment = PreviewSupport.environment()
        FloatingMicrophoneView(
            coordinator: environment.dictationCoordinator,
            settingsStore: environment.settingsStore,
            prepareForSettingsLinkActivation: {},
            onDragChanged: { _ in },
            onDragEnded: { _ in }
        )
    .padding(40)
}
