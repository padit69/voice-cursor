# Security

VoiceCursor handles microphone input, clipboard contents, accessibility automation, and provider API keys.

## Reporting

Please avoid public disclosure for issues involving secret storage, unintended clipboard exposure, or unexpected cross-app automation. Open a private report if the hosting platform supports it, or contact the maintainers directly.

## Design Constraints

- API keys must be stored in Keychain.
- Clipboard contents should be restored after automatic paste.
- Accessibility permission should only be used for the paste shortcut flow.
- Provider profiles should not log secrets.
