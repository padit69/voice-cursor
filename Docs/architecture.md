# Architecture

VoiceCursor is organized as a native macOS SwiftUI app with AppKit bridges for system-level behavior.

## Layers

- `App`: app entry point, delegate, dependency graph.
- `Features`: user-facing workflows and views.
- `Services`: system integration and provider logic.
- `Models`: codable state and shared domain types.
- `DesignSystem`: small reusable native UI components.

## Dictation Flow

1. Capture the currently focused app.
2. Request microphone and provider-specific permissions.
3. Record audio to a temporary WAV file.
4. Stop recording and send audio to the selected provider.
5. Show the transcript preview.
6. If enabled, reactivate the captured app and paste via clipboard plus Cmd+V.
7. Restore the previous clipboard string.

## Provider Model

Providers implement `TranscriptionProvider`. The dictation coordinator does not know whether a provider is Apple Local, Whisper CLI, OpenAI-compatible, or a custom API.
