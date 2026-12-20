---
id: WP-033
type: task
title: "Build frosted dark-glass Preferences sidebar shell (General, Appearance, Shortcuts, Privacy, Updates) with search and version footer"
feature: preferences-redesign
parent:
status: done
model: Gemini 4 Neon (Low)
touches: [Sources/WaitPaste/PreferencesView.swift]
owner: Gemini Helium (Medium)
branch:
pr: "https://github.com/bobber205/wait-paste"
blocked_on:
created: 2026-12-20
updated: 2026-12-20
---
## Why
The current grouped `Form` Preferences window looks generic and cramped compared to WaitPaste's dark-glass shelf.

## What
- Redesign `PreferencesView` into a 720×520 frosted dark-glass split view with a translucent left sidebar (`General`, `Appearance`, `Shortcuts`, `Privacy`, `Updates`), sidebar search box, and bottom version pill.
- Keep `PreferencesWindowController` sizing clean (`720×520`) with `isReleasedWhenClosed = false` and `collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]`.
- Add reusable `PrefsCard` and `PrefsSectionHeader` components.

## Acceptance criteria
- [ ] Left sidebar displays search field, all 5 tabs with crisp SF Symbol icons, active blue highlight, and version footer.
- [ ] Window matches Concept 1 dark-glass proportions and opens cleanly without console warnings or crashes.

## Verification


## Notes


## Log
- 2026-12-20 (Gemini Helium (Medium)) Created.
- 2026-12-20 (Gemini Helium (Medium)) Shipped in v0.1.25 Concept 1 Preferences redesign
