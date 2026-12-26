---
id: WP-040
type: task
title: Add Copy OCR Text action to screenshot context menu and Quick Look
feature: pre-launch-polish
parent:
status: todo
model: Gemini 4 Helium (Low)
touches: [Sources/WaitPaste/ShelfView.swift, Sources/WaitPaste/QuickLookPanel.swift]
owner:
branch:
pr:
blocked_on:
created: 2026-12-26
updated: 2026-12-26
---
## Why
PasteDeck already runs out-of-process Vision OCR and indexes `ocr_text` for every screenshot, but users currently have no one-click way to copy that extracted text to the clipboard (unlike Paste, Tinycast, and PasteNow).

## What
- Add a **Copy OCR Text** item to the card context menu in `ShelfView.swift` when `item.ocrText` is non-empty.
- Add a **Copy OCR Text** button next to the OCR preview in `QuickLookPanel.swift`.

## Acceptance criteria
- [ ] Screenshot/image cards with non-empty `ocrText` show **Copy OCR Text** in the right-click context menu and Quick Look.
- [ ] Clicking it writes the extracted OCR text to the system pasteboard.

## Verification


## Notes


## Log
- 2026-12-26 (Gemini Helium (Medium)) Created.
