import Foundation

struct TranscriptionRequest {
    let audioFileURL: URL
    let language: RecognitionLanguage
    let prompt: String
}
