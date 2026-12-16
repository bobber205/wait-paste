---
id: WP-004
type: task
title: "Build floating ShelfPanel, horizontal card carousel, instant search, and PasteService"
feature: core-engine-and-mvp-shelf
parent:
status: in-progress
model: Gemini 4 Neon (Low)
touches: [Sources/WaitPaste/]
owner: Gemini 4 Neon (Low)
branch: ticket/WP-004-shelf-panel-and-paste-service
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
Provide the core Paste-style floating bottom card shelf with fast keyboard-driven pasting and instant search.

## What


## Acceptance criteria
- [ ] `ShelfPanel` (`NSPanel`) floats over full-screen Spaces on the active display and dismisses on `Esc` or outside click.
- [ ] Horizontal card carousel supports `←`/`→` navigation, `Return` (paste), `Shift+Return` (plain text), and `Cmd+1`..`Cmd+9` instant paste.
- [ ] Typing immediately filters via FTS5 search; `PasteService` writes to pasteboard and simulates `Cmd+V` when Accessibility is granted (with graceful fallback).

## Verification


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-16 (Gemini 4 Neon (Low)) Claimed on ticket/WP-004-shelf-panel-and-paste-service.
