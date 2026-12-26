---
id: WP-047
type: task
title: Sync Paste Stack active state when toggled from the menu bar
feature: pre-launch-polish
parent:
status: todo
model: Gemini 4 Helium (Low)
touches: [Sources/WaitPaste/WaitPasteApp.swift]
owner:
branch:
pr:
blocked_on:
created: 2026-12-26
updated: 2026-12-26
---
## Why
Toggling **Paste Stack** from the menu bar currently calls `controller.pasteStack.toggleActive()` without updating `controller.shelfViewModel.isPasteStackActive`, leaving the toggle switch inside the shelf out of sync.

## What
- Update the menu bar button in `WaitPasteApp.swift` to call a shared helper on `AppController` (or sync `shelfViewModel.isPasteStackActive = pasteStack.isActive` in both places).
- Also sync when Paste Stack auto-closes after pasting the final item.

## Acceptance criteria
- [ ] Toggling Paste Stack from the menu bar or the shelf always keeps both UI states in sync.
- [ ] Auto-closing an empty Paste Stack resets the shelf toggle to off.

## Verification


## Notes


## Log
- 2026-12-26 (Gemini Helium (Medium)) Created.
