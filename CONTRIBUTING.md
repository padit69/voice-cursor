# Contributing

## Local Setup

1. Install Xcode.
2. Open `VoiceCursor/VoiceCursor.xcodeproj`.
3. Run `./Scripts/build.sh` from the repository root.

## Code Style

- Keep SwiftUI views thin.
- Put app behavior in feature coordinators or services.
- Keep provider-specific code under `Services/Transcription/Providers/`.
- Do not store secrets in `UserDefaults`.
- Prefer native macOS controls and system colors.

## Pull Requests

- Explain the user-facing behavior changed.
- Include manual test notes for permission, recording, paste, and provider changes.
- Keep unrelated refactors out of feature PRs.
