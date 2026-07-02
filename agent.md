# VoiceCursor Agent Guide

## Project Goal

VoiceCursor is a native macOS menu bar utility for voice-to-text input. It records speech, transcribes it through a configurable provider, then pastes the final transcript back into the app that was focused before recording started.

The app should feel like a small system utility, not a web app inside a desktop window.

## Current Direction

- Native SwiftUI for app UI.
- AppKit bridge only where macOS system integration requires it.
- Menu bar first, Settings second, floating microphone panel third.
- Provider-agnostic transcription core. OpenAI is one provider profile, not the architecture center.
- Prefer simple persistent storage: `UserDefaults` for app settings, Keychain for secrets, files only for user-configured provider profiles if needed.
- Avoid SwiftData unless transcript history or searchable local records become a real feature.

## Target Folder Structure

```text
VoiceCursor/
  VoiceCursor.xcodeproj/
  VoiceCursor/
    App/
    Features/
      MenuBar/
      FloatingMicrophone/
      Settings/
      Dictation/
    Services/
      Audio/
      Transcription/
      Paste/
      Permissions/
      Storage/
    Models/
    DesignSystem/
    Resources/
    Utilities/
  VoiceCursorTests/
  VoiceCursorUITests/
Docs/
Scripts/
.github/workflows/
```

## Architecture Rules

- Keep views thin. Put state and behavior in feature view models or services.
- Do not put provider-specific logic in dictation core.
- Define shared provider contracts under `Services/Transcription/`.
- Keep provider adapters isolated under `Services/Transcription/Providers/`.
- Do not store API keys in `UserDefaults`; use Keychain.
- Do not hard-code one vendor as the default architecture.
- Keep paste behavior isolated in `Services/Paste/`.
- Keep permission prompting/checking isolated in `Services/Permissions/`.

## Provider Model

Use a common protocol for all transcription engines:

```swift
protocol TranscriptionProvider {
    var id: String { get }
    var displayName: String { get }
    var capabilities: ProviderCapabilities { get }

    func transcribe(_ request: TranscriptionRequest) async throws -> TranscriptionResult
}
```

Provider categories:

- Apple Local Speech
- Whisper-compatible local CLI
- OpenAI-compatible HTTP APIs
- Custom HTTP transcription APIs
- Future streaming/realtime providers

Provider settings should be modeled as profiles, not hard-coded switches.

## macOS UI Rules

- Use `MenuBarExtra` for the primary app surface.
- Use a native Settings window with sidebar navigation.
- Use AppKit `NSPanel` or `NSWindow` bridge for the floating microphone panel.
- Use SF Symbols for icons.
- Use macOS system colors/materials instead of custom web-style palettes.
- Keep text compact and system-like: most body text should be around native macOS sizing.
- Do not create marketing-style hero pages or dashboard cards.
- Settings should use native controls: `Toggle`, `Picker`, `Form`, `LabeledContent`, buttons with clear labels.

## Required macOS Integration

Before implementing recording/paste behavior, make these explicit:

- `Info.plist`
- `VoiceCursor.entitlements`
- Microphone usage description
- Speech recognition usage description
- Accessory app behavior via `LSUIElement` if app should not show in Dock
- Accessibility permission flow for sending paste shortcut
- Sandbox decision for local binary execution and cross-app paste behavior

## Open Source Hygiene

- Keep git root at repository root.
- Do not commit `.DS_Store`, `DerivedData`, `build`, or `xcuserdata`.
- Keep generated local state out of git.
- Add docs for permissions and provider setup before release.
- Keep scripts simple and runnable from repo root.
- Every provider adapter should have clear setup instructions.

## Testing Priorities

Add unit tests first for non-UI logic:

- Terminal safe paste sanitizer
- Provider profile validation
- HTTP request building
- HTTP response parsing
- Settings encoding/decoding
- Permission state mapping

Manual test checklist:

- Fresh install permission prompts
- Start/stop recording from menu bar
- Start/stop recording from floating microphone
- Cancel without paste
- Paste into TextEdit, Notes, Terminal, Cursor, and browser text fields
- Clipboard restoration after paste
- Provider switch behavior

## Build Check

Use this from repo root:

```sh
xcodebuild -project VoiceCursor/VoiceCursor.xcodeproj -scheme VoiceCursor -configuration Debug -derivedDataPath /tmp/VoiceCursorDerivedData build
```

The project should build cleanly before commits that change architecture, project settings, or app entry points.
