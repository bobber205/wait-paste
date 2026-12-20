---
id: WP-029
type: task
title: Add optional private CloudKit (iCloud) sync across Macs
feature: go-to-market
parent:
status: todo
model: Gemini 4 Neon (Low)
touches: [Sources/WaitPasteCore/, Sources/WaitPaste/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-20
updated: 2026-12-20
---
## Why
Private iCloud sync across Macs is the #1 feature gap vs Paste ($29.99/yr) and PastePal ($14.99) for multi-Mac users—offering it as an opt-in, zero-server CloudKit feature makes WaitPaste unbeatable at $14.99 once.

## What
- Add an opt-in private `CKDatabase` (`privateCloudDatabase`) sync engine syncing clips, pinboards, and blobs on a background queue, disabled by default for 100% local-first privacy.

## Acceptance criteria
- [ ] Opt-in toggle in Preferences syncs history & pinboards across two Macs signed into the same iCloud account without blocking the main thread.
- [ ] Off by default; zero network traffic when disabled.

## Verification


## Notes


## Log
- 2026-12-20 (Gemini 4 Neon (Low)) Created.
