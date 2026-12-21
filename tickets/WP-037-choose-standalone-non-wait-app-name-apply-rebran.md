---
id: WP-037
type: task
title: "Choose standalone non-Wait* app name, apply rebrand across app/bundle ID/docs, and adopt fresh icon"
feature: go-to-market
parent:
status: todo
model: Gemini 4 Helium (Low)
touches: [build.sh, Sources/, README.md, docs/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-21
updated: 2026-12-21
---
## Why
Each app is shipping **standalone** on the Mac App Store (no "Wait* Mac Pack" bundle), so WaitPaste is getting a fresh, standalone Mac-native name and icon without the `Wait*` prefix or `W` branding before App Store Connect submission (`WP-030`).

## Name Candidates (Mac-native clipboard / OCR shelf)
1. **ClipShelf** — Literal, clear, immediately communicates the visual dark-glass shelf (check MAS name availability).
2. **Shelfbox** — Warm, tactile, memorable single word.
3. **SnipShelf** — Highlights both snippets and screenshot OCR.
4. **PasteDeck** — Evokes the horizontal card carousel + Paste Stack deck.
5. **Cardclip** — Short, crisp, nods to visual cards + clipboard.
6. **Stackclip** — Highlights Paste Stack + clipboard utility.
7. **Clipglass** — Subtle nod to the frosted dark-glass UI.
8. **Trayback** — Quirky, clean single word for recalling copied items.

## What
- Pick the final name (verify Mac App Store & domain availability).
- Drop in the fresh non-`W` app icon generated in the WaitCam session.
- Update display name, `CFBundleName`, `CFBundleIdentifier`, StoreKit product ID, support/privacy URLs, `README.md`, `docs/pricing.html`, and `docs/PITCH.md` before creating the final App Store Connect record.

## Acceptance criteria
- [ ] Final standalone name chosen and verified available on the Mac App Store.
- [x] Fresh icon (no `W`/`Wait*` branding) installed and rebuilt cleanly.
- [ ] All user-facing strings, bundle ID, IAP ID, and GTM docs updated to the new name.

## Verification


## Notes


## Log
- 2026-12-21 (Gemini Helium (Medium)) Created.
