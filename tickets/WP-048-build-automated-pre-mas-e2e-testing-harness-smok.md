---
id: WP-048
type: task
title: "Build automated pre-MAS E2E testing harness (smoke, GUI, sandbox & StoreKit)"
feature: pre-launch-polish
parent:
status: todo
model: Gemini 4 Helium (Medium)
touches: [Sources/WaitPaste/, scripts/, docs/TEST_PLAN.md]
owner:
branch:
pr:
blocked_on:
created: 2026-12-28
updated: 2026-12-28
---
## Why
Unit tests (`swift test`) cover `WaitPasteCore`, but regressions in AppKit mouse/drag handling, global hotkeys, cross-app pasting, out-of-process Vision OCR, App Sandbox entitlements, and StoreKit 2 can only be caught reliably by running automated E2E checks against the signed `.app` before every TestFlight / Mac App Store build.

## What
1. **Testability hooks in `Sources/WaitPaste/` (zero UX impact):**
   - Honor `WAITPASTE_STORE_DIR` (and optional `WAITPASTE_DEFAULTS_SUITE`) in `AppController.openStoreOrAbort()` so E2E runs use an isolated temp SQLite/blob store and never pollute live clipboard history.
   - Add stable `.accessibilityIdentifier(...)` tags across `ShelfView.swift`, `PreferencesView.swift`, and `PasteStackHUD.swift` (`shelf.root`, `shelf.searchField`, `shelf.card.<idx>`, `shelf.filter.<kind>`, `shelf.pinboard.<name>`, `prefs.shelfEdge`, `stack.hud`, `stack.pasteNext`).
2. **Headless Live-System Smoke (`scripts/e2e-smoke.sh` + `scripts/pasteboard-helper.swift`):**
   - Launch signed `WaitPaste.app` with `WAITPASTE_STORE_DIR=$(mktemp -d)`.
   - Write real `NSPasteboard` payloads (plain text, code, URL, file URL, PNG with `"PASTEDECK_OCR_TEST_99"`, and `org.nspasteboard.ConcealedType`).
   - Assert SQLite rows/kinds, `blobs/`, FTS5 OCR match, zero leaked `WaitPasteOCRHelper` processes, and zero `com.apple.sandbox` `deny` logs.
3. **MAS Bundle & Sandbox Gate (`scripts/verify-mas-bundle.sh`):**
   - Verify `codesign -vvv`, `LSUIElement == true`, `com.apple.security.app-sandbox` on main binary, `com.apple.security.inherit` on `WaitPasteOCRHelper`, and absence of `AutoUpdater` symbols in `#if APP_STORE` builds.
4. **GUI & StoreKit Automation:**
   - Add `scripts/e2e-gui.sh` (Accessibility / `orca computer` against signed `.app` + TextEdit) verifying `⇧⌘V`, single-click select, double-click & `Shift`+double-click paste, drag-and-drop card into TextEdit, keyboard nav/pinboards, Paste Stack 3-item FIFO, and Preferences persistence across relaunch.
   - Document & wire `PasteDeck.storekit` (`SKTestSession`) + `WaitPasteUITests` in the MAS Xcode project (alongside `WP-025` / `WP-026`).
5. **One-command runner (`scripts/release-check.sh`):**
   - Runs `swift test` → build → `verify-mas-bundle.sh` (with `--mas`) → `e2e-smoke.sh` → `e2e-gui.sh`.

## Acceptance criteria
- [ ] `WAITPASTE_STORE_DIR` env var isolates SQLite + blobs cleanly without touching `~/Library/Application Support/WaitPaste/`.
- [ ] Key controls in `ShelfView`, `PreferencesView`, and `PasteStackHUD` expose stable `.accessibilityIdentifier(...)` tags.
- [ ] `scripts/e2e-smoke.sh` passes end-to-end against the real signed `.app` (capture, privacy filter, out-of-process Vision OCR FTS5 match, no leaked helper).
- [ ] `scripts/verify-mas-bundle.sh` validates signing, `LSUIElement`, sandbox/inherit entitlements, and `AutoUpdater` exclusion on MAS builds.
- [ ] `scripts/e2e-gui.sh` verifies `⇧⌘V`, single-click, double-click, `Shift`+double-click, drag-and-drop into TextEdit, and Paste Stack FIFO.
- [ ] `scripts/release-check.sh` runs the full pre-release pipeline in one command and `docs/TEST_PLAN.md` documents it.

## Verification
Run `./scripts/release-check.sh` locally and verify exit code `0` with all unit, smoke, and GUI assertions passing and temp directories cleaned up.

## Notes
Designed from the E2E testing architecture review on 2026-12-28. StoreKit 2 `SKTestSession` (`PasteDeck.storekit`) hooks in once `WP-025`/`WP-026` create the MAS Xcode project.


## Log
- 2026-12-28 (Gemini 4 Neon (Medium)) Created.
