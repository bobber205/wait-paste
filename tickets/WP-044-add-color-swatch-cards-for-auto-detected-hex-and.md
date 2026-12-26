---
id: WP-044
type: task
title: Add Color Swatch cards for auto-detected hex and rgb() strings
feature: pre-launch-polish
parent:
status: todo
model: Gemini 4 Helium (Medium)
touches: [Sources/WaitPasteCore/, Sources/WaitPaste/ShelfView.swift, Tests/WaitPasteTests/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-26
updated: 2026-12-26
---
## Why
Auto-detecting hex (`#3B82F6`, `#FFF`) and `rgb(...)` strings on demand and rendering a live color swatch gives PasteDeck the same instant visual polish as Paste, Tinycast, PastePal, and Raycast with zero DB migration.

## What
- Add a pure-Swift `ColorParser` in `WaitPasteCore` (parses 3/6/8-digit hex and `rgb()`/`rgba()` strings strictly so ordinary text never false-positives).
- Render a live swatch card in `ShelfView.swift` when `ColorParser.parse(item.plainText)` succeeds (showing the swatch + normalized hex/RGB label).
- Add unit tests in `Tests/WaitPasteTests/`.

## Acceptance criteria
- [ ] Copying `#2E8B57`, `#fff`, or `rgb(59, 130, 246)` displays a crisp color swatch on the shelf card.
- [ ] Unit tests verify valid formats and reject non-color strings.

## Verification


## Notes


## Log
- 2026-12-26 (Gemini Helium (Medium)) Created.
