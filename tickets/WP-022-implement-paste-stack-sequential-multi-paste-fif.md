---
id: WP-022
type: task
title: Implement Paste Stack (sequential multi-paste FIFO/LIFO queue and floating HUD)
feature: windows-version
parent:
status: dropped
model: Gemini 4 Neon (Low)
touches: [windows/src/WaitPaste.App/Views/, windows/src/WaitPaste.App/ViewModels/, windows/src/WaitPaste.App/Services/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-20
---
## Why
Paste Stack lets users copy multiple fields in a row (e.g. from a spreadsheet or email) and paste them sequentially one by one via a compact floating HUD.

## What
- Implement `PasteStackService` supporting FIFO (default) and LIFO modes, enqueueing copied items while active, and popping the next item on paste.
- Build floating `PasteStackHudWindow` (`NEXT · Ctrl+V`) showing the queued items, current next item highlight, FIFO/LIFO toggle, **Paste Next** button, click-to-paste any item, remove item, and Clear/Stop controls.
- Support toggling Paste Stack from the shelf toolbar, system tray menu, or keyboard shortcut.

## Acceptance criteria
- [ ] Activating Paste Stack opens the floating `NEXT · Ctrl+V` HUD and automatically queues newly copied items.
- [ ] Clicking **Paste Next** (or any queued item) pastes directly into the active app and advances the queue.
- [ ] FIFO/LIFO toggle, individual item removal, and Clear/Stop work reliably.
- [ ] Paste Stack HUD stays topmost without stealing focus from the target app.

## Verification
Manual test on Windows copying 4 fields from Notepad and sequentially pasting them into a form.


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-20 (Gemini Helium (Medium)) Put on hold / out of consideration for now.
