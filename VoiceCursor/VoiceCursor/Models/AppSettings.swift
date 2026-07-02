import Foundation

struct AppSettings: Codable, Equatable {
    var recognitionLanguage: RecognitionLanguage
    var selectedProviderID: String
    var autoPasteTranscript: Bool
    var terminalSafePaste: Bool
    var floatingMicrophoneEnabled: Bool
    var floatingMicrophonePosition: CodablePoint
    var providerProfiles: [ProviderProfile]

    init(
        recognitionLanguage: RecognitionLanguage = .vietnamese,
        selectedProviderID: String = ProviderProfile.appleLocalID,
        autoPasteTranscript: Bool = true,
        terminalSafePaste: Bool = true,
        floatingMicrophoneEnabled: Bool = true,
        floatingMicrophonePosition: CodablePoint = CodablePoint(x: 1200, y: 680),
        providerProfiles: [ProviderProfile] = ProviderProfile.defaults
    ) {
        self.recognitionLanguage = recognitionLanguage
        self.selectedProviderID = selectedProviderID
        self.autoPasteTranscript = autoPasteTranscript
        self.terminalSafePaste = terminalSafePaste
        self.floatingMicrophoneEnabled = floatingMicrophoneEnabled
        self.floatingMicrophonePosition = floatingMicrophonePosition
        self.providerProfiles = providerProfiles
        ensureValidSelection()
    }

    var selectedProvider: ProviderProfile {
        providerProfiles.first { $0.id == selectedProviderID }
            ?? providerProfiles.first
            ?? ProviderProfile.defaults[0]
    }

    mutating func ensureValidSelection() {
        if providerProfiles.isEmpty {
            providerProfiles = ProviderProfile.defaults
        }

        for defaultProfile in ProviderProfile.defaults where !providerProfiles.contains(where: { $0.id == defaultProfile.id }) {
            providerProfiles.append(defaultProfile)
        }

        if !providerProfiles.contains(where: { $0.id == selectedProviderID }) {
            selectedProviderID = providerProfiles[0].id
        }
    }
}
