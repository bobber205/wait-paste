---
id: WP-046
type: task
title: Add PDF text indexing/preview or file Quick Look support
feature: pre-launch-polish
parent:
status: todo
model: Gemini 4 Neon (Low)
touches: [Sources/WaitPasteOCRHelper/, Sources/WaitPaste/QuickLookPanel.swift, Sources/WaitPaste/ShelfView.swift]
owner:
branch:
pr:
blocked_on:
created: 2026-12-26
updated: 2026-12-26
---
## Why
Tinycast and PastePal support PDF text indexing and richer file previews. Adding lightweight `PDFKit` support keeps PasteDeck competitive for document-heavy workflows with zero third-party deps.

## What
- Extend `WaitPasteOCRHelper` (or a small helper path) to extract text from copied `.pdf` file URLs using built-in `PDFKit` so PDF content is searchable via FTS5.
- Render page 1 thumbnail / preview for `.pdf` items in `QuickLookPanel.swift` and `ShelfView.swift`.

## Acceptance criteria
- [ ] Copying a PDF file extracts searchable text out-of-process without bloating main app RAM.
- [ ] Quick Look displays a crisp preview of the PDF file.

## Verification


## Notes


## Log
- 2026-12-26 (Gemini Helium (Medium)) Created.
