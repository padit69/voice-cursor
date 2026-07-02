import Foundation
import Observation

@MainActor
@Observable
final class AppSettingsStore {
    private let defaults: UserDefaults
    private let storageKey = "VoiceCursor.AppSettings.v1"

    @ObservationIgnored var onSettingsChanged: (() -> Void)?

    var settings: AppSettings {
        didSet {
            save()
            onSettingsChanged?()
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(AppSettings.self, from: data) {
            var settings = decoded
            settings.ensureValidSelection()
            self.settings = settings
        } else {
            self.settings = AppSettings()
        }
    }

    func resetProviderDefaults() {
        settings.providerProfiles = ProviderProfile.defaults
        settings.selectedProviderID = ProviderProfile.appleLocalID
    }

    func upsertProvider(_ profile: ProviderProfile) {
        if let index = settings.providerProfiles.firstIndex(where: { $0.id == profile.id }) {
            settings.providerProfiles[index] = profile
        } else {
            settings.providerProfiles.append(profile)
        }
        settings.ensureValidSelection()
    }

    func deleteProvider(id: String) {
        guard let profile = settings.providerProfiles.first(where: { $0.id == id }),
              !profile.isBuiltIn else {
            return
        }

        settings.providerProfiles.removeAll { $0.id == id }
        settings.ensureValidSelection()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(settings) else {
            return
        }
        defaults.set(data, forKey: storageKey)
    }
}
