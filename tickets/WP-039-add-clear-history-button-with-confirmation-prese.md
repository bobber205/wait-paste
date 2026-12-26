---
id: WP-039
type: task
title: "Add Clear History button (with confirmation, preserving pinned items) in Settings and menu bar"
feature: pre-launch-polish
parent:
status: todo
model: Gemini 4 Helium (Low)
touches: [Sources/WaitPasteCore/ClipboardStore.swift, Sources/WaitPaste/PreferencesView.swift, Sources/WaitPaste/WaitPasteApp.swift]
owner:
branch:
pr:
blocked_on:
created: 2026-12-26
updated: 2026-12-26
---
## Why
Every major Mac clipboard manager (Paste, Maccy, PastePal, Tinycast, Raycast, Alfred) ships a one-click **Clear History** button so users can quickly wipe unpinned history after accidentally copying sensitive content.

## What
- Add `clearUnpinnedHistory()` to `ClipboardStore` (deletes `WHERE pinboard_id IS NULL` and runs `pruneOrphanBlobs()`).
- Add a destructive **Clear History…** button with a confirmation alert in **Settings → Privacy** (`PreferencesView.swift`) and the menu bar (`WaitPasteApp.swift`).
- Refresh `shelfViewModel.reload()` and `controller.refreshStats()` immediately after clearing.

## Acceptance criteria
- [ ] Clicking **Clear History…** asks for confirmation before deleting.
- [ ] Unpinned history and orphaned blobs are deleted immediately; pinned items in Pinboards are preserved.
- [ ] Menu bar status count updates right away.

## Verification


## Notes


## Log
- 2026-12-26 (Gemini Helium (Medium)) Created.
