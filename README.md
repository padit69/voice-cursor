# VoiceCursor

VoiceCursor is a native macOS menu bar app for speech-to-text input. It records your voice, transcribes the audio through a selected provider, then pastes the final transcript into the app that was focused before recording started.

## Features

- Menu bar first workflow.
- Floating microphone button across Spaces and fullscreen apps.
- Start, stop, and cancel recording.
- Automatic paste into the previous focused app.
- Clipboard restoration after paste.
- Terminal safe paste mode.
- Native Settings window.
- Provider-agnostic transcription layer.
- Apple Local Speech provider.
- Whisper-compatible local CLI provider.
- OpenAI-compatible and custom HTTP provider profiles.
- API keys stored in Keychain.

## Requirements

- macOS 14 or newer.
- Xcode 26 or newer for local development.
- Microphone permission.
- Speech Recognition permission for Apple Local.
- Accessibility permission for automatic paste.

## Build

```sh
./Scripts/build.sh
```

Or directly:

```sh
xcodebuild -project VoiceCursor/VoiceCursor.xcodeproj -scheme VoiceCursor -configuration Release -derivedDataPath VoiceCursor/build CODE_SIGN_IDENTITY= CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO build
```

For a Debug build:

```sh
CONFIGURATION=Debug ./Scripts/build.sh
```

For a Developer ID signed Release build:

```sh
SIGNING=developer-id APPLE_TEAM_ID=YOUR_TEAM_ID ./Scripts/build.sh clean build
```

GitHub releases are created from tags like `v1.0.0`. To enable signing and notarization in GitHub Actions, set repository variable `ENABLE_CODE_SIGNING=true` and provide these secrets: `BUILD_CERTIFICATE_BASE64`, `P12_PASSWORD`, `APPLE_ID`, `APPLE_APP_SPECIFIC_PASSWORD`, and `APPLE_TEAM_ID`.

## Provider Setup

Apple Local works without an API key. HTTP providers use multipart form upload with fields `file`, `model`, `language`, and `prompt`. OpenAI-compatible APIs can use the default profile and a Keychain-stored API key.

Whisper CLI providers expect a local executable and optional model path. The default argument template supports `{audio}`, `{model}`, and `{language}` placeholders.

## Repository Layout

```text
VoiceCursor/VoiceCursor/
  App/
  Features/
  Services/
  Models/
  DesignSystem/
  Utilities/
Docs/
Scripts/
```

See [agent.md](agent.md) and [Docs/architecture.md](Docs/architecture.md) for implementation conventions.
