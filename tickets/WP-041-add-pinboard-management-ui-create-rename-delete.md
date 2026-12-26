---
id: WP-041
type: task
title: "Add Pinboard management UI (Create, Rename, Delete custom pinboards) on the shelf tab bar"
feature: pre-launch-polish
parent:
status: todo
model: Gemini 4 Helium (Medium)
touches: [Sources/WaitPaste/ShelfView.swift, Sources/WaitPaste/ShelfViewModel.swift]
owner:
branch:
pr:
blocked_on:
created: 2026-12-26
updated: 2026-12-26
---
## Why
`ClipboardStore` already implements `createPinboard`, `renamePinboard`, and `deletePinboard`, but users have no UI on the shelf tab bar to create, rename, or delete custom Pinboards.

## What
- Add a subtle `+` button at the end of `tabPillBar` in `ShelfView.swift` to create a new custom Pinboard.
- Add a right-click context menu on Pinboard tabs (`Rename…`, `Delete`).
- Wire `renamePinboard(id:name:)` and `deletePinboard(id:)` in `ShelfViewModel.swift` (calling `reloadPinboards()` and clearing `activePinboardID` if deleted).

## Acceptance criteria
- [ ] Users can create a custom Pinboard directly from the shelf tab bar.
- [ ] Users can rename or delete custom Pinboards via right-click context menu.
- [ ] Changes persist across restarts and immediately refresh the tab bar.

## Verification


## Notes


## Log
- 2026-12-26 (Gemini Helium (Medium)) Created.
