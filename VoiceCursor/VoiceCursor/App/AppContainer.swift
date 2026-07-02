import Foundation

@MainActor
enum AppContainer {
    static let shared = AppEnvironment()
}
