# Device Support and NFC Policy

## Decision

The app ships for both iPhone and iPad targets and treats NFC availability as a runtime capability.

## Capability Handling

- Always check NFCNDEFReaderSession.readingAvailable before starting a session.
- If unavailable, show a clear user-facing error: "NFC is not available on this device."
- Use device-agnostic UX copy ("device" instead of "iPhone") in scan/write prompts.

## Product Behavior

- App launch and link management remain available on all supported devices.
- NFC scan/write actions fail gracefully with a clear alert when hardware support is absent.
- No hidden crashes or silent failures are acceptable for unsupported NFC hardware.

## Release Acceptance Checks

- Build target remains universal (iPhone + iPad), with runtime NFC gating.
- Scan and write prompts use device-agnostic text.
- Unsupported-device path shows a visible alert and does not start scanning state.
