---
id: WP-012
type: task
title: Add in-app update checker and one-click update from the menu bar
feature: paste-stack-transforms-and-distribution
parent:
status: done
model: Gemini 4 Hydrogen (Medium)
touches: [Sources/WaitPaste/, Sources/WaitPasteCore/, build.sh]
owner: Gemini 4 Neon (Low)
branch: ticket/WP-012-in-app-updates
pr: "https://github.com/bobber205/wait-paste/pull/12"
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
Let users update WaitPaste directly from the menu bar (like Lovely Arlen) without manually downloading and dragging a new DMG.

## What


## Acceptance criteria
- [x] Checks GitHub Releases (or a `version.json` manifest) on launch and via a 'Check for Updates…' menu bar item.
- [x] Shows an 'Update available' indicator in the menu bar / shelf when a newer version is published.
- [x] Downloads the latest release bundle, verifies it, replaces the running `.app` in `/Applications`, and relaunches cleanly.
- [x] Unit tests cover version comparison and release manifest parsing.

## Verification


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-16 (Gemini 4 Neon (Low)) Claimed on ticket/WP-012-in-app-updates.
- 2026-12-16 (Gemini 4 Neon (Low)) Implemented UpdateChecker (semver + GitHub Releases DMG parsing) and menu bar update check (14/14 passing tests)
