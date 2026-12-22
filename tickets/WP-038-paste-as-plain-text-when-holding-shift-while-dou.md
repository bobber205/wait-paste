---
id: WP-038
type: task
title: Paste as plain text when holding Shift while double-clicking a card
feature: go-to-market
parent:
status: done
model: Gemini 4 Helium (Low)
touches: [Sources/WaitPaste/ShelfView.swift]
owner: Gemini Helium (Low)
branch:
pr: "https://github.com/bobber205/wait-paste"
blocked_on:
created: 2026-12-22
updated: 2026-12-22
---
## Why
`⇧Return` already pastes as plain text via keyboard; mouse users should get the same muscle memory by holding `Shift` while double-clicking a card.

## What
- In `CardDragNSView.mouseUp(with:)` (`Sources/WaitPaste/ShelfView.swift`), check `event.modifierFlags.contains(.shift)` on `clickCount >= 2` and pass `plainTextOnly: true` to `onDoubleClick` / `viewModel.pasteAt(index, plainTextOnly:)`.
- Briefly mention `⇧Double-Click` in the Shortcuts tab or card tooltip/README if helpful.

## Acceptance criteria
- [x] Double-clicking a card without `Shift` preserves normal rich HTML/RTF paste.
- [x] Holding `Shift` while double-clicking a card pastes as plain text only (`plainTextOnly: true`).

## Verification


## Notes


## Log
- 2026-12-22 (Gemini Helium (Medium)) Created.
- 2026-12-22 (Gemini Helium (Low)) Implemented Shift+double-click plain-text paste and updated shelf header logo (v0.1.38)
