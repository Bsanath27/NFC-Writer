# Launch Smoke Tests

## Scope

This checklist covers pre-launch smoke validation for core NFC workflows:

- NFC scan flow
- NFC write flow (text and saved link)
- Link persistence flow

## Test Environment

- Physical iPhone with NFC-capable hardware
- At least 2 NFC tags:
  - 1 writable NDEF tag with enough capacity
  - 1 read-only or unsupported tag (if available)
- Clean app install for persistence checks

## Smoke Scenarios

### 1. Scan Text Tag

- Action: Tap Scan and present a text NDEF tag.
- Expected:
  - Scanning indicator appears.
  - Scan succeeds with success feedback.
  - Decoded text appears in Recent Scans.

### 2. Scan URI Tag

- Action: Tap Scan and present a URI NDEF tag.
- Expected:
  - URI is decoded correctly.
  - Entry appears in Recent Scans feed.

### 3. Write Quick Text

- Action: Enter short text in Quick Write and trigger write.
- Expected:
  - Session prompt appears.
  - Write succeeds and success UI is shown.
  - Reading the same tag returns written payload.

### 4. Write Saved Link

- Action: Create a link in Wallet, open preview, hold-to-write.
- Expected:
  - Write flow starts and succeeds.
  - Reading the tag returns expected URI payload.

### 5. Multiple Tags Nearby

- Action: Present 2 tags together during scan/write.
- Expected:
  - App shows message requesting one tag only.
  - Session continues polling instead of hard-failing.

### 6. Oversized Payload Guard

- Action: Attempt writing payload larger than tag capacity.
- Expected:
  - Write is rejected before writeNDEF.
  - User sees clear error alert.

### 7. Unsupported or Read-Only Tag

- Action: Attempt write on unsupported/read-only tag.
- Expected:
  - App shows explicit unsupported/read-only error alert.
  - App returns to idle state cleanly.

### 8. Persistence Across Relaunch

- Action: Add links, terminate app, relaunch app.
- Expected:
  - Link list remains intact.
  - No seeded demo data appears on fresh launch.

## Pass Criteria

- All scenarios complete with expected outcomes.
- No crashes, no frozen scan state, no silent failures.
- User-visible errors are shown for all failure paths.
