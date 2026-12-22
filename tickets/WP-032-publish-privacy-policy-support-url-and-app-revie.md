---
id: WP-032
type: task
title: "Publish Privacy Policy, Support URL, and App Review notes for MAS submission"
feature: go-to-market
parent:
status: todo
model: Gemini 4 Helium (Low)
touches: [docs/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-20
updated: 2026-12-20
---
## Why
App Store Connect requires a public Privacy Policy URL and Support URL before submission, and clear App Review notes prevent Guideline 2.4.5 rejections.

## What
- Add a concise Privacy Policy (explicitly stating 100% local SQLite storage, zero analytics/telemetry, password-manager exclusion, **Data Not Collected**).
- Add a Support URL (GitHub Issues or WaitPaste landing page).
- Draft App Review Notes explaining:
  - Direct Paste is **optional and OFF by default** in Preferences; the app works 100% standalone via **Copy to Clipboard & Dismiss** (and drag-and-drop) with zero Accessibility permission required.
  - `WaitPasteOCRHelper` runs out-of-process with `com.apple.security.inherit` sandbox entitlement.
  - Step-by-step instructions to test `⇧⌘V`, type-to-search, Vision OCR, Slack rich paste, Paste Stack, and StoreKit 2 unlock.

## Acceptance criteria
- [x] Privacy Policy (`docs/PRIVACY_POLICY.md`) and App Review Notes (`docs/APP_REVIEW_NOTES.md`) drafted and ready to paste into App Store Connect.
- [ ] Public URLs linked in App Store Connect once `WP-030` is unblocked.

## Verification


## Notes


## Log
- 2026-12-20 (Gemini Helium (Medium)) Created.
