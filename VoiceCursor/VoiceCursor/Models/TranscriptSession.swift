import Foundation

struct TranscriptSession: Identifiable, Equatable {
    let id: UUID
    let createdAt: Date
    let providerName: String
    let language: RecognitionLanguage
    let text: String

    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        providerName: String,
        language: RecognitionLanguage,
        text: String
    ) {
        self.id = id
        self.createdAt = createdAt
        self.providerName = providerName
        self.language = language
        self.text = text
    }
}
