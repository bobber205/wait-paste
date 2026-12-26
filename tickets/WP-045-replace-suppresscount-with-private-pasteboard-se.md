---
id: WP-045
type: task
title: Replace suppressCount with private pasteboard self-write UTI marker in ClipboardMonitor and PasteService
feature: pre-launch-polish
parent:
status: todo
model: Gemini 4 Helium (Low)
touches: [Sources/WaitPaste/ClipboardMonitor.swift, Sources/WaitPaste/PasteService.swift]
owner:
branch:
pr:
blocked_on:
created: 2026-12-26
updated: 2026-12-26
---
## Why
`suppressCount += 1` in `ClipboardMonitor` can drift if another app writes to the pasteboard right as PasteDeck pastes. Stamping a private UTI marker (like Tinycast's `internalType`) guarantees PasteDeck never re-captures its own paste.

## What
- Define a shared pasteboard marker type (e.g. `NSPasteboard.PasteboardType("local.alexwait.pastedeck.internal")`).
- Stamp the marker in `PasteService` when writing to `NSPasteboard.general`.
- Skip capture in `ClipboardMonitor` whenever `types.contains(markerType.rawValue)` (keeping `suppressCount` removed or minimal).

## Acceptance criteria
- [ ] Pasting from PasteDeck never creates a duplicate entry in history even under rapid clipboard activity.
- [ ] External copies without the marker continue capturing normally.

## Verification


## Notes


## Log
- 2026-12-26 (Gemini Helium (Medium)) Created.
