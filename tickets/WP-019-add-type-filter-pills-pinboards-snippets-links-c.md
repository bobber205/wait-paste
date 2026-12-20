---
id: WP-019
type: task
title: "Add type filter pills, Pinboards (Snippets, Links, custom tabs), and Jump to Context"
feature: windows-version
parent:
status: dropped
model: Gemini 4 Helium (Medium)
touches: [windows/src/WaitPaste.App/Views/, windows/src/WaitPaste.App/ViewModels/, windows/src/WaitPaste.Core/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-20
---
## Why
Users need fast filtering by content type, permanent Pinboards that never expire, and Jump-to-Context to find neighboring items copied around the same time.

## What
- Add primary type filter pills (`All`, `Code`, `Text`, `Screenshots`) with `Alt+1`–`Alt+4` and `Tab`/`Shift+Tab` cycling, plus secondary filters (`Links`, `Images`, `Files`).
- Add Pinboard tabs (`Clipboard`, `Snippets`, `Links`, plus user-created custom pinboards) with `Ctrl+[` / `Ctrl+]` tab switching, `Ctrl+P` to pin/unpin the selected card, and context menu to create/rename/delete pinboards.
- Add Jump to Chronological Context (`Ctrl+J`) from any filtered or search view to clear filters and scroll to that item in the main timeline.

## Acceptance criteria
- [ ] Primary and secondary type filters work via click and keyboard shortcuts (`Alt+1..4`, `Tab`/`Shift+Tab`).
- [ ] Users can create, rename, and delete custom Pinboards, switch tabs with `Ctrl+[` / `Ctrl+]`, and pin/unpin items with `Ctrl+P`.
- [ ] Pinned items persist across restarts and are excluded from history retention pruning.
- [ ] `Ctrl+J` jumps from a search/filter result to its chronological neighborhood in the main Clipboard view.

## Verification
Manual test on Windows + unit tests for pinboard queries in `WaitPaste.Core.Tests`.


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-20 (Gemini Helium (Medium)) Put on hold / out of consideration for now.
