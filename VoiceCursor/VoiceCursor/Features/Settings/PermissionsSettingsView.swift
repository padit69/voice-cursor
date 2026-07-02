import AppKit
import SwiftUI

struct PermissionsSettingsView: View {
    @Environment(AppEnvironment.self) private var environment

    var body: some View {
        Group {
            Section {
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

                PermissionRow(
                    title: "Accessibility",
                    subtitle: "Required to paste transcript into the focused app.",
                    systemImage: "cursorarrow.click",
                    status: environment.permissionService.accessibilityStatus,
                    actionTitle: "Open"
                ) {
                    environment.permissionService.requestAccessibility()
                }
            } header: {
                Text("Required")
                    .settingsSectionHeader()
            }

            Section {
                Button {
                    environment.permissionService.refresh()
                } label: {
                    Label("Refresh Status", systemImage: "arrow.clockwise")
                }
            } footer: {
                Text("Use refresh after changing permissions in System Settings.")
                    .settingsSectionFooter()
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
        Form {
            PermissionsSettingsView()
                .environment(PreviewSupport.environment())
        }
        .formStyle(.grouped)
        .navigationTitle("Permissions")
    }
    .frame(width: 760, height: 500)
}
