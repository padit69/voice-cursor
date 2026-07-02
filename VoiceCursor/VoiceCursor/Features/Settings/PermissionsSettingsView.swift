import AppKit
import SwiftUI

struct PermissionsSettingsView: View {
    @Environment(AppEnvironment.self) private var environment

    var body: some View {
        SettingsPane("Permissions") {
            SettingsGroup("Required") {
                PermissionRow(
                    title: "Microphone",
                    subtitle: "Required for recording audio.",
                    systemImage: "mic",
                    status: environment.permissionService.microphoneStatus,
                    actionTitle: voiceActionTitle(environment.permissionService.microphoneStatus)
                ) {
                    Task {
                        if environment.permissionService.microphoneStatus == .notDetermined {
                            await environment.permissionService.requestMicrophone()
                        } else {
                            environment.permissionService.refresh()
                        }
                    }
                }

                SettingsDivider()

                PermissionRow(
                    title: "Speech Recognition",
                    subtitle: "Required for Apple Local transcription.",
                    systemImage: "waveform",
                    status: environment.permissionService.speechStatus,
                    actionTitle: voiceActionTitle(environment.permissionService.speechStatus)
                ) {
                    Task {
                        if environment.permissionService.speechStatus == .notDetermined {
                            await environment.permissionService.requestSpeech()
                        } else {
                            environment.permissionService.refresh()
                        }
                    }
                }

                SettingsDivider()

                PermissionRow(
                    title: "Accessibility",
                    subtitle: "Required to paste transcript into the focused app.",
                    systemImage: "cursorarrow.click",
                    status: environment.permissionService.accessibilityStatus,
                    actionTitle: "Open"
                ) {
                    environment.permissionService.requestAccessibility()
                }
            }

            SettingsGroup("Status") {
                SettingsRow("Refresh", subtitle: "Use this after changing permissions in System Settings.") {
                    Button {
                        environment.permissionService.refresh()
                    } label: {
                        Label("Refresh", systemImage: "arrow.clockwise")
                    }
                }
            }
        }
        .onAppear {
            environment.permissionService.refresh()
        }
    }

    private func voiceActionTitle(_ status: PermissionStatus) -> String {
        status == .notDetermined ? "Request" : "Refresh"
    }
}

#Preview("Permissions Settings") {
    NavigationSplitView {
        Text("Sidebar")
    } detail: {
        PermissionsSettingsView()
            .environment(PreviewSupport.environment())
    }
    .frame(width: 760, height: 500)
}
