---
id: WP-013
type: task
title: Add Quick Info (common form details like address/email/phone) with one-click Paste Stack loading
feature: paste-stack-transforms-and-distribution
parent:
status: done
model: Gemini 4 Hydrogen (Medium)
touches: [Sources/WaitPasteCore/, Sources/WaitPaste/]
owner: Gemini 4 Neon (Low)
branch: ticket/WP-013-quick-info
pr: "https://github.com/bobber205/wait-paste/pull/13"
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
Surface frequently pasted personal/form details (address, email, phone, ZIP, common links) with instant suggestions and one-click Paste Stack loading for filling out forms.

## What


## Acceptance criteria
- [ ] Local-only `Quick Info` store (stored locally, never synced/logged externally) supports editable fields and groups (e.g. Name, Email, Phone, Street, City/State/ZIP, Full Address).
- [ ] Opening the shelf or typing field keywords (`addr`, `email`, `phone`, `zip`) surfaces matching Quick Info suggestion chips.
- [ ] One-click 'Load into Paste Stack' queues an entire address/contact group in FIFO order so users can paste field-by-field into a form.
- [ ] Unit tests cover Quick Info search matching and Paste Stack group queuing.

## Verification


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-16 (Gemini 4 Neon (Low)) Claimed on ticket/WP-013-quick-info.
- 2026-12-16 (Gemini 4 Neon (Low)) Implemented local QuickInfoStore with keyword matching and Paste Stack group queuing (15/15 passing tests)
