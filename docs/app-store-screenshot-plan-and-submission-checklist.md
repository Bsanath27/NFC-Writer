# App Store Screenshot Plan and Final Submission Checklist

This checklist assumes T-000003 is complete and app icons are already in the asset catalog.

## Screenshot Scope

- App: NFC Writer
- Screenshots needed for first release: iPhone + iPad
- Orientation: Portrait only
- UI language: English (U.S.)
- Build used for capture: Release candidate build (same as submission build)

## Device Matrix

Capture and upload the following sets:

| Family | Preferred Device Class | Minimum Upload Count | Notes |
| --- | --- | --- | --- |
| iPhone | 6.7-inch display class | 3 (target 5) | Covers iPhone listing. |
| iPad | 12.9-inch display class | 3 (target 5) | Required because app supports iPad. |

## Shot List (Use Same Story On Both Device Families)

Use these five screenshots in order for iPhone and iPad.

| Order | Screen | Overlay Copy | Capture Notes |
| --- | --- | --- | --- |
| 1 | Link library with sample saved links | Save your most-used links | Show at least 4 realistic links; no personal data. |
| 2 | Add/Edit link flow | Create clean link presets | Show URL field with valid https URL. |
| 3 | Write preview screen | Preview before writing to tag | Highlight selected link name + URL preview. |
| 4 | NFC writing in progress state | Tap device to NFC tag | Show active writing guidance text. |
| 5 | Successful write confirmation | Written successfully in seconds | Show clear success state with return path to library. |

## Capture Preparation Checklist

- [ ] Use a stable release candidate build (no debug menus, no placeholder strings).
- [ ] Seed deterministic sample links for consistent screenshots.
- [ ] Enable full battery and network indicators; avoid alarm/location indicators.
- [ ] Use clean wallpaper/background context where visible.
- [ ] Ensure Dynamic Type is default and UI is not clipped.
- [ ] Confirm app icon and app name are final on home screen (if shown in any frame).

## Screenshot Production Checklist

- [ ] Capture all 5 screenshots for iPhone 6.7-inch class.
- [ ] Capture all 5 screenshots for iPad 12.9-inch class.
- [ ] Verify each image is crisp, no simulator bezels, no keyboard overlays.
- [ ] Verify no PII, private URLs, or internal test identifiers appear.
- [ ] Keep copy and visuals consistent between iPhone and iPad sets.
- [ ] Export with deterministic names:
  - iphone-67-01-library.png ... iphone-67-05-success.png
  - ipad-129-01-library.png ... ipad-129-05-success.png

## App Store Upload Checklist

- [ ] Upload iPhone set in the intended display order.
- [ ] Upload iPad set in the intended display order.
- [ ] Confirm the first screenshot communicates core value in under 2 seconds.
- [ ] Verify all screenshot overlays match the metadata tone and claims.
- [ ] Re-check screenshot crop previews in App Store Connect before submit.

## Final Submission Gate (Go/No-Go)

Mark Go only when every item below is true:

- [ ] Metadata fields are complete from docs/app-store-connect-metadata-pack.md.
- [ ] Screenshot sets for iPhone and iPad are uploaded and ordered.
- [ ] Privacy policy/support URLs resolve publicly.
- [ ] Build selected in App Store Connect matches tested release candidate.
- [ ] Reviewer notes mention NFC hardware requirement and expected unsupported-device behavior.
- [ ] No placeholders remain in App Store Connect text fields.