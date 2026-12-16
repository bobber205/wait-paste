---
id: WP-011
type: task
title: "Add Preferences window, Compact List mode, shelf edge docking, and DMG packaging"
feature: paste-stack-transforms-and-distribution
parent:
status: done
model: Gemini 4 Hydrogen (Low)
touches: [Sources/WaitPaste/, build.sh, package-dmg.sh]
owner: Gemini 4 Neon (Low)
branch: ticket/WP-011-preferences-and-dmg
pr: "https://github.com/bobber205/wait-paste/pull/11"
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
Finish user customization and provide a one-step macOS DMG installer.

## What


## Acceptance criteria
- [x] Preferences window configures global hotkey, retention limits, ignored apps, shelf edge (bottom/top/left/right), Compact List mode, and Launch at Login (`SMAppService.mainApp`).
- [x] `build.sh` and `package-dmg.sh` produce ad-hoc signed `dist/WaitPaste.app` and drag-to-Applications `dist/WaitPaste.dmg`.

## Verification


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-16 (Gemini 4 Neon (Low)) Claimed on ticket/WP-011-preferences-and-dmg.
- 2026-12-16 (Gemini 4 Neon (Low)) Added Preferences window, shelf edge docking, Launch at Login, and build.sh/package-dmg.sh
