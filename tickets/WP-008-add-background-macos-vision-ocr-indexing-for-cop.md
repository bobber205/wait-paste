---
id: WP-008
type: task
title: Add background macOS Vision OCR indexing for copied screenshots and images
feature: rich-cards-pinboards-and-ocr
parent:
status: done
model: Gemini 4 Hydrogen (Medium)
touches: [Sources/WaitPaste/, Sources/WaitPasteCore/]
owner: Gemini 4 Neon (Low)
branch: ticket/WP-008-vision-ocr
pr: "https://github.com/bobber205/wait-paste/pull/8"
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
Make text inside copied screenshots and images searchable just like regular text.

## What


## Acceptance criteria
- [x] Background macOS Vision `VNRecognizeTextRequest` extracts text from newly captured screenshots and images.
- [x] Extracted OCR text is indexed in SQLite FTS5 so searching words inside a screenshot returns that card.

## Verification


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-16 (Gemini 4 Neon (Low)) Claimed on ticket/WP-008-vision-ocr.
- 2026-12-16 (Gemini 4 Neon (Low)) Added background Vision OCR indexing for screenshots and images into FTS5
