---
id: WP-025
type: task
title: "Add MAS App Sandbox build (#if APP_STORE), sandboxed WaitPasteOCRHelper, and Copy-to-Clipboard default"
feature: go-to-market
parent:
status: todo
model: Gemini 4 Neon (Low)
touches: [Package.swift, build.sh, Sources/WaitPaste/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-20
updated: 2026-12-20
---
## Why
Apple App Review (Guideline 2.4.5) requires Mac App Store apps to run inside App Sandbox, forbids self-updating DMGs, and routinely rejects mandatory Accessibility `CGEvent` keystroke injection.

## What
- Add `#if APP_STORE` build configuration in `Package.swift` / `build.sh`.
- Add `com.apple.security.app-sandbox` entitlement to `WaitPaste` and `com.apple.security.inherit` to `WaitPasteOCRHelper`.
- In `#if APP_STORE`: default paste action to **Copy to Clipboard & Dismiss** (zero Accessibility prompt), compile out `AutoUpdater`, and wire Launch at Login via `SMAppService.mainApp`.

## Acceptance criteria
- [ ] Sandboxed `#if APP_STORE` build launches cleanly, captures clipboard items, and runs `WaitPasteOCRHelper` without sandbox violations.
- [ ] Direct/Homebrew build remains unchanged with 1-click Direct Paste and hourly GitHub `AutoUpdater`.
- [ ] `AutoUpdater` is completely excluded from the `#if APP_STORE` binary.

## Verification


## Notes


## Log
- 2026-12-20 (Gemini 4 Neon (Low)) Created.
