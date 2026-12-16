---
id: WP-020
type: task
title: "Build rich card previews, Quick Look overlay (Space), inline editor (Ctrl+E), and Transform menu (Alt+Enter)"
feature: windows-version
parent:
status: todo
model: Gemini 4 Hydrogen (Medium)
touches: [windows/src/WaitPaste.App/Views/, windows/src/WaitPaste.App/ViewModels/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
Rich visual cards, instant Quick Look inspection, inline editing, and Transform-on-Paste make the shelf genuinely fast for code, screenshots, colors, and text.

## What
- Upgrade card templates in `ShelfWindow` to render:
  - Image & screenshot thumbnails with dimensions badge
  - Color swatches for hex/RGB colors
  - Domain badge & clean preview for URLs
  - Monospace syntax-tinted preview for code snippets
  - File list preview with file count & icons
  - Source app icon, title, and relative timestamp header
- Build Quick Look overlay (`Space`) showing full text/code/image/metadata without closing the shelf.
- Build inline text editor (`Ctrl+E`) to edit a card's text before pasting (with Save & Paste or Save only).
- Build Transform-on-Paste menu (`Alt+Enter`) wired to `TransformEngine`.

## Acceptance criteria
- [ ] Cards display rich previews tailored to their `ContentKind` (image thumbnail, color swatch, link domain, monospace code, file list).
- [ ] Pressing `Space` toggles a clean Quick Look preview overlay for the selected card.
- [ ] Pressing `Ctrl+E` opens inline editing for text/code cards and persists edits cleanly.
- [ ] Pressing `Alt+Enter` opens the Transform menu and pastes the transformed result directly into the active app.

## Verification
Manual test on Windows with text, code, URL, hex color, file, and screenshot items.


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
