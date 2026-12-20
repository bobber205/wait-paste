---
id: WP-023
type: task
title: "Add Preferences window, copy sound effects with Mute toggle, startup-at-login, and shelf customization"
feature: windows-version
parent:
status: dropped
model: Gemini 4 Helium (Medium)
touches: [windows/src/WaitPaste.App/Views/, windows/src/WaitPaste.App/Services/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-20
---
## Why
Users need a clean Preferences window to customize WaitPaste's hotkey, shelf position, copy sound (including an explicit Mute toggle), retention, ignored apps, and Windows startup behavior.

## What
- Build `PreferencesWindow` (`Ctrl+,`) backed by JSON settings in `%LOCALAPPDATA%\WaitPaste\settings.json`.
- Include settings for:
  - Global hotkey recorder (default `Ctrl+Shift+V`)
  - Shelf dock edge (Bottom / Top / Left / Right) & Compact list mode toggle
  - Copy sound selector (built-in subtle sounds) + explicit **Mute copy sound** toggle
  - History retention limit (count / days) & Clear History button
  - Ignored apps list (pre-populated with common password managers, editable)
  - **Launch at Windows startup** toggle (manages `HKCU\Software\Microsoft\Windows\CurrentVersion\Run\WaitPaste`)
- Implement `SoundPlayer` honoring the Mute toggle.

## Acceptance criteria
- [ ] Preferences window opens via `Ctrl+,` or system tray menu and persists all settings across restarts.
- [ ] Changing the global hotkey or shelf dock edge takes effect immediately without restarting.
- [ ] Copy sound plays on capture when unmuted and is completely silent when **Mute copy sound** is enabled.
- [ ] **Launch at Windows startup** cleanly adds/removes the `HKCU\...\Run` registry entry.

## Verification
Manual test on Windows verifying each setting persists and takes effect immediately.


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-20 (Gemini Helium (Medium)) Put on hold / out of consideration for now.
