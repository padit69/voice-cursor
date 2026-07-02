import SwiftUI

@main
struct VoiceCursorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    private let environment = AppContainer.shared

    var body: some Scene {
        Settings {
            SettingsWindow()
                .environment(environment)
                .frame(minWidth: 760, minHeight: 500)
        }
    }
}
