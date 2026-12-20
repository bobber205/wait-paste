---
id: WP-031
type: task
title: Execute Homebrew cask / Direct DMG channel transition at MAS launch (retire free cask or split paid/trial)
feature: go-to-market
parent:
status: todo
model: Gemini 4 Hydrogen (Low)
touches: [README.md, docs/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-20
updated: 2026-12-20
---
## Why
Keeping a free full-featured Homebrew cask alongside a paid `$14.99` Mac App Store listing cannibalizes MAS conversions. We need a deliberate channel split before MAS launch.

## What
- Decide between: (a) retiring the free full-feature `bobber205/tap/wait-paste` cask at MAS launch, (b) converting Direct/Homebrew to a trial/limited edition, or (c) selling a separate licensed Direct build (keeps 1-click `CGEvent` Direct Paste + `AutoUpdater`).
- Update `README.md`, `docs/pricing.html`, `docs/PITCH.md`, and `bobber205/homebrew-tap` to match the chosen strategy on launch day.

## Acceptance criteria
- [ ] Channel decision recorded in ticket notes.
- [ ] `README.md` points users to the Mac App Store as the primary install method at launch (with Direct/Homebrew clearly positioned per the decision).

## Verification


## Notes


## Log
- 2026-12-20 (Gemini Helium (Medium)) Created.
