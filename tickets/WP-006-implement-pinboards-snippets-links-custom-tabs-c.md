---
id: WP-006
type: task
title: "Implement Pinboards (Snippets, Links, custom tabs, Cmd+P pin, Cmd+[/] switch)"
feature: rich-cards-pinboards-and-ocr
parent:
status: done
model: Gemini 4 Hydrogen (Medium)
touches: [Sources/WaitPasteCore/, Sources/WaitPaste/]
owner: Gemini 4 Neon (Low)
branch: ticket/WP-006-pinboards
pr: "https://github.com/bobber205/wait-paste/pull/6"
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
Let users organize permanent snippets, links, and templates in dedicated Pinboard tabs that never expire.

## What


## Acceptance criteria
- [x] Top tab bar shows `Clipboard` plus user-created Pinboards (seeded with `Snippets` and `Links`).
- [x] Supports creating, renaming, reordering Pinboards, pinning with `Cmd+P` or drag-to-tab, and switching with `Cmd+[` / `Cmd+]`.
- [x] Pinned items are excluded from history retention pruning.

## Verification


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-16 (Gemini 4 Neon (Low)) Claimed on ticket/WP-006-pinboards.
- 2026-12-16 (Gemini 4 Neon (Low)) Implemented Pinboards (Snippets, Links, custom tabs, Cmd+P pin, Cmd+[/] switch) with 9/9 passing tests
