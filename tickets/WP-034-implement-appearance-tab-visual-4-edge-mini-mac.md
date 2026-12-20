---
id: WP-034
type: task
title: "Implement Appearance tab: visual 4-edge mini Mac screen picker, Menu Bar Icon grid, Compact List Mode toggle, and Copy Sound + Mute + Play button"
feature: preferences-redesign
parent:
status: done
model: Gemini 4 Helium (Medium)
touches: [Sources/WaitPaste/PreferencesView.swift]
owner: Gemini Helium (Medium)
branch:
pr: "https://github.com/bobber205/wait-paste"
blocked_on:
created: 2026-12-20
updated: 2026-12-20
---
## Why
Screen Position, Menu Bar Icon, Compact Mode, and Copy Sound are the most visual WaitPaste settings and deserve tactile, Concept 1 controls.

## What
- Build visual 4-edge **Screen Position** picker (mini MacBook display cards for `Left`, `Top`, `Bottom`, `Right` with glowing blue edge indicator and checkmark badge).
- Build **Menu Bar Icon** 4-card grid selector with active checkmark badge.
- Build **Compact List Mode** toggle card.
- Build **Sounds & Feedback** card with Copy Sound dropdown, circular blue Play button, and explicit **Mute** toggle.

## Acceptance criteria
- [ ] Clicking any mini Mac screen updates `shelfEdge` immediately.
- [ ] Clicking any Menu Bar Icon card updates `menuBarIcon` immediately.
- [ ] Sound dropdown, circular Play button, and Mute toggle work and disable preview when muted.

## Verification


## Notes


## Log
- 2026-12-20 (Gemini Helium (Medium)) Created.
- 2026-12-20 (Gemini Helium (Medium)) Shipped in v0.1.25 Concept 1 Preferences redesign
