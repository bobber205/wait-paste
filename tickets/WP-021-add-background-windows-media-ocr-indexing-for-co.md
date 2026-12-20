---
id: WP-021
type: task
title: Add background Windows.Media.Ocr indexing for copied images and screenshots
feature: windows-version
parent:
status: dropped
model: Gemini 4 Helium (Medium)
touches: [windows/src/WaitPaste.App/Services/, windows/src/WaitPaste.Core/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-20
---
## Why
Matching macOS WaitPaste's background Vision OCR, Windows users should be able to search words *inside* copied screenshots and images immediately.

## What
- Implement `OcrService` in `WaitPaste.App` using WinRT `Windows.Media.Ocr.OcrEngine.TryCreateFromUserProfileLanguages()`.
- Run OCR asynchronously on a background queue whenever an image/screenshot is captured so clipboard capture stays instant.
- Persist extracted OCR text into `ClipboardStore` and update the SQLite FTS5 index.
- Surface OCR text in Quick Look (with a "Copy OCR Text" action) and allow searching image cards by their OCR content.

## Acceptance criteria
- [ ] Copying a screenshot containing readable text automatically populates `ocr_text` in SQLite in the background without blocking UI or capture.
- [ ] Searching for a word visible inside a copied screenshot returns that screenshot card in the shelf.
- [ ] Quick Look displays extracted OCR text and offers a one-click copy action.
- [ ] Gracefully degrades (no crash) if no Windows OCR language pack is installed.

## Verification
Manual test on Windows by taking a screenshot with text (Win+Shift+S), waiting ~1s, and searching for words from the screenshot in WaitPaste.


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-20 (Gemini Helium (Medium)) Put on hold / out of consideration for now.
