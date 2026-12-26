---
id: WP-042
type: task
title: Wire Compact List Mode toggle in ShelfView so Settings -> Appearance works
feature: pre-launch-polish
parent:
status: todo
model: Gemini 4 Helium (Medium)
touches: [Sources/WaitPaste/ShelfView.swift]
owner:
branch:
pr:
blocked_on:
created: 2026-12-26
updated: 2026-12-26
---
## Why
**Compact List Mode** is already a live toggle in **Settings → Appearance**, but `ShelfView` never reads `@AppStorage("compactMode")`—leaving a dead toggle that hurts polish and App Review trust.

## What
- Read `@AppStorage("compactMode")` in `ShelfView.swift`.
- When enabled, tighten card padding/dimensions, font size, and shelf height (`ShelfPanel.swift` if needed) so noticeably more items fit on screen at once.

## Acceptance criteria
- [ ] Toggling **Compact List Mode** in **Settings → Appearance** visibly switches the shelf between standard cards and compact layout.
- [ ] Both horizontal and vertical shelf edges render cleanly in compact mode.

## Verification


## Notes


## Log
- 2026-12-26 (Gemini Helium (Medium)) Created.
