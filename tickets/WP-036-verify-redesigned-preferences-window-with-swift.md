---
id: WP-036
type: task
title: "Verify redesigned Preferences window with swift test, build, install, and visual check"
feature: preferences-redesign
parent:
status: done
model: Gemini 4 Helium (Low)
touches: [build.sh]
owner: Gemini Helium (Medium)
branch:
pr: "https://github.com/bobber205/wait-paste"
blocked_on:
created: 2026-12-20
updated: 2026-12-20
---
## Why
Ensure the redesigned Preferences window builds, passes tests, installs cleanly, and looks right on screen.

## What
- Run `swift test` and `./build.sh`.
- Install `dist/WaitPaste.app` to `/Applications/WaitPaste.app` and relaunch.
- Verify the window visually via Orca Computer Use (or ask Alex to press `⌘,` if hidden) and close out tickets.

## Acceptance criteria
- [ ] `swift test` passes 100%.
- [ ] `dist/WaitPaste.app` builds signed with `WaitPaste Dev` and relaunches cleanly.

## Verification


## Notes


## Log
- 2026-12-20 (Gemini Helium (Medium)) Created.
- 2026-12-20 (Gemini Helium (Medium)) Shipped in v0.1.25 Concept 1 Preferences redesign
