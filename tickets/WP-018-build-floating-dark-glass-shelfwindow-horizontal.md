---
id: WP-018
type: task
title: "Build floating dark-glass ShelfWindow, horizontal card carousel, search bar, and system tray"
feature: windows-version
parent:
status: dropped
model: Gemini 4 Neon (Low)
touches: [windows/src/WaitPaste.App/Views/, windows/src/WaitPaste.App/ViewModels/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-20
---
## Why
Deliver WaitPaste's signature floating dark-glass bottom shelf experience on Windows with instant keyboard navigation and a lightweight system tray presence.

## What
- Build `ShelfWindow` (WPF borderless topmost `Window`, `ShowInTaskbar=False`, `WS_EX_TOOLWINDOW`) with Windows 11 Mica/Acrylic dark-glass backdrop (`DwmSetWindowAttribute`) and clean translucent fallback on Windows 10.
- Position the shelf on the active monitor (where the cursor or foreground window is) with full per-monitor DPI awareness (`PerMonitorV2`), supporting bottom/top/left/right dock edges.
- Build horizontal card carousel with smooth mouse-wheel/horizontal scrolling, live FTS5 search bar (auto-focused on open), and full keyboard navigation: `←`/`→`, `Enter` (paste), `Shift+Enter` (plain text), `Ctrl+1..9` (instant paste visible card #1–#9), `Del` (delete card), `Esc` (clear search, then close).
- Add system tray icon (`NotifyIcon`) with context menu: Open Shelf, Paste Stack, Preferences, Check for Updates, Quit.

## Acceptance criteria
- [ ] Pressing `Ctrl+Shift+V` opens the floating dark-glass shelf on the active monitor at the configured edge without stealing taskbar space.
- [ ] Typing immediately filters cards via FTS5; `←`/`→`, `Enter`, `Shift+Enter`, `Ctrl+1..9`, `Del`, and `Esc` all work reliably.
- [ ] Clicking outside the shelf or pressing `Esc` dismisses it and restores focus to the previous window.
- [ ] System tray icon is present with working menu actions.

## Verification
Manual test on Windows 10/11 (including multi-monitor and mixed-DPI setups if available).


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-20 (Gemini Helium (Medium)) Put on hold / out of consideration for now.
