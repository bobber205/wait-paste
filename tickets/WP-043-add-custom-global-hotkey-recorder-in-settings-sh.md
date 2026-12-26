---
id: WP-043
type: task
title: Add custom Global Hotkey recorder in Settings -> Shortcuts (default Shift+Cmd+V)
feature: pre-launch-polish
parent:
status: todo
model: Gemini 4 Neon (Low)
touches: [Sources/WaitPaste/HotkeyManager.swift, Sources/WaitPaste/PreferencesView.swift, Sources/WaitPaste/WaitPasteApp.swift]
owner:
branch:
pr:
blocked_on:
created: 2026-12-26
updated: 2026-12-26
---
## Why
`⇧⌘V` collides with Paste, Maccy, and *Paste Without Formatting* in VS Code/Docs/browsers. `HotkeyManager` already accepts arbitrary `keyCode` and `modifiers`, so exposing a recorder in Settings eliminates a major adoption blocker.

## What
- Persist custom hotkey (`hotkeyKeyCode`, `hotkeyModifiers`) in `UserDefaults`, defaulting to `kVK_ANSI_V` + `cmdKey | shiftKey`.
- Add a clean keycap recorder control in **Settings → Shortcuts** (with a **Reset to ⇧⌘V** button).
- Re-register `HotkeyManager` live whenever the shortcut changes (and reflect the active shortcut label in `WaitPasteApp` menu bar + Settings).

## Acceptance criteria
- [ ] Users can record a new global hotkey in **Settings → Shortcuts** and it takes effect immediately without restarting.
- [ ] Resetting restores `⇧⌘V`, and custom shortcuts persist across launches.

## Verification


## Notes


## Log
- 2026-12-26 (Gemini Helium (Medium)) Created.
