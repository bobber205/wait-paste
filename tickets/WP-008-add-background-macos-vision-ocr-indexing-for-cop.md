---
id: WP-008
type: task
title: Add background macOS Vision OCR indexing for copied screenshots and images
feature: rich-cards-pinboards-and-ocr
parent:
status: todo
model: Gemini 4 Hydrogen (Medium)
touches: [Sources/WaitPaste/, Sources/WaitPasteCore/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
Make text inside copied screenshots and images searchable just like regular text.

## What


## Acceptance criteria
- [ ] Background macOS Vision `VNRecognizeTextRequest` extracts text from newly captured screenshots and images.
- [ ] Extracted OCR text is indexed in SQLite FTS5 so searching words inside a screenshot returns that card.

## Verification


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
