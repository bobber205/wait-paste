---
id: WP-009
type: task
title: Implement Paste Stack (FIFO/LIFO multi-paste queue and floating NEXT HUD pill)
feature: paste-stack-transforms-and-distribution
parent:
status: in-progress
model: Gemini 4 Neon (Low)
touches: [Sources/WaitPasteCore/, Sources/WaitPaste/]
owner: Gemini 4 Neon (Low)
branch: ticket/WP-009-paste-stack
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
Enable sequential multi-paste (Paste Stack) so users can copy multiple fields and paste them in order without alt-tabbing.

## What


## Acceptance criteria
- [ ] Paste Stack supports FIFO and LIFO modes with a toggleable floating mini-HUD pill showing the numbered queue and highlighted `NEXT · Cmd+V` item.
- [ ] Pasting pops the next item automatically; HUD includes Clear and Pause controls.
- [ ] Unit tests cover FIFO/LIFO queue ordering and pop behavior.

## Verification


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-16 (Gemini 4 Neon (Low)) Claimed on ticket/WP-009-paste-stack.
