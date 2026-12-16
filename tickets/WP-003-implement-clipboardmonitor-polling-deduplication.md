---
id: WP-003
type: task
title: "Implement ClipboardMonitor polling, deduplication, and global HotkeyManager (Shift+Cmd+V)"
feature: core-engine-and-mvp-shelf
parent:
status: done
model: Gemini 4 Hydrogen (Medium)
touches: [Sources/WaitPaste/]
owner: Gemini 4 Neon (Low)
branch: ticket/WP-003-clipboard-monitor-and-hotkey-manager
pr: "https://github.com/bobber205/wait-paste/pull/3"
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
Capture clipboard changes reliably in the background and open WaitPaste from anywhere with a global hotkey.

## What


## Acceptance criteria
- [x] `ClipboardMonitor` observes `NSPasteboard.general.changeCount` (250ms), skips ignored/concealed items, and saves to `ClipboardStore`.
- [x] `HotkeyManager` registers a global hotkey (`Shift+Cmd+V` by default) via Carbon `RegisterEventHotKey` without requiring Accessibility permission.

## Verification


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-16 (Gemini 4 Neon (Low)) Claimed on ticket/WP-003-clipboard-monitor-and-hotkey-manager.
- 2026-12-16 (Gemini 4 Neon (Low)) Implemented ClipboardMonitor (250ms polling + privacy/classification) and Carbon HotkeyManager (Shift+Cmd+V)
