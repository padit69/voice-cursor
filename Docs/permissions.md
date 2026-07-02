# Permissions

VoiceCursor needs three macOS permission groups.

## Microphone

Required for all providers because the app records voice audio locally before transcription.

## Speech Recognition

Required only for the Apple Local provider.

## Accessibility

Required for automatic paste. VoiceCursor restores focus to the target app and sends Cmd+V after placing the transcript on the clipboard.

If Accessibility is not granted, transcription can still complete, but automatic paste will not run.
