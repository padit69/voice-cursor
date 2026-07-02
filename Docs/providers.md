# Providers

VoiceCursor uses provider profiles rather than hard-coded vendors.

## Apple Local

Uses macOS Speech Recognition. No network or API key is required.

## Whisper CLI

Runs a user-selected Whisper-compatible executable. Configure the binary path, optional model path, and argument template.

Supported placeholders:

- `{audio}`: recorded WAV file path
- `{model}`: configured model path
- `{language}`: provider language code

## HTTP API

Uploads multipart form data to a configured endpoint.

Fields:

- `file`
- `model`
- `language`
- `prompt`

The response parser reads transcript text from a dot path such as `text` or `data.0.text`.
