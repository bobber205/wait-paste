---
id: WP-031
type: task
title: Execute Homebrew cask / Direct DMG channel transition at MAS launch (retire free cask or split paid/trial)
feature: go-to-market
parent:
status: done
model: Gemini 4 Helium (Low)
touches: [README.md, docs/]
owner: Gemini Helium (Medium)
branch:
pr: "https://github.com/bobber205/homebrew-tap"
blocked_on:
created: 2026-12-20
updated: 2026-12-21
---
## Why
Keeping a free full-featured Homebrew cask alongside a paid `$14.99` Mac App Store listing cannibalizes MAS conversions. We need a deliberate channel split before MAS launch.

## What
- Decide between: (a) retiring the free full-feature `bobber205/tap/wait-paste` cask at MAS launch, (b) converting Direct/Homebrew to a trial/limited edition, or (c) selling a separate licensed Direct build (keeps 1-click `CGEvent` Direct Paste + `AutoUpdater`).
- Update `README.md`, `docs/pricing.html`, `docs/PITCH.md`, and `bobber205/homebrew-tap` to match the chosen strategy on launch day.

## Acceptance criteria
- [x] Channel decision recorded: retired free `bobber205/tap/wait-paste` cask; **PasteDeck** ships exclusively on the Mac App Store.
- [x] `README.md` points users to the Mac App Store and `Casks/wait-paste.rb` removed from `bobber205/homebrew-tap`.

## Verification


## Notes


## Log
- 2026-12-20 (Gemini Helium (Medium)) Created.
- 2026-12-21 (Gemini Helium (Medium)) Retired wait-paste cask from homebrew-tap and updated README
