---
id: WP-010
type: task
title: Add Transform on Paste (Opt+Return) and Jump to Context (Cmd+J)
feature: paste-stack-transforms-and-distribution
parent:
status: done
model: Gemini 4 Hydrogen (Medium)
touches: [Sources/WaitPasteCore/, Sources/WaitPaste/]
owner: Gemini 4 Neon (Low)
branch: ticket/WP-010-transforms-and-jump-to-context
pr: "https://github.com/bobber205/wait-paste/pull/10"
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
Add quick text transforms on paste and chronological context jumping from search results.

## What


## Acceptance criteria
- [x] `Opt+Return` opens a transform menu: strip formatting, trim whitespace, unwrap lines, JSON pretty-print, base64 decode, slugify, extract URLs, wrap in code fence.
- [x] `Cmd+J` from any search or filtered result jumps to that item's position in the full chronological timeline.
- [x] Unit tests cover all text transforms.

## Verification


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-16 (Gemini 4 Neon (Low)) Claimed on ticket/WP-010-transforms-and-jump-to-context.
- 2026-12-16 (Gemini 4 Neon (Low)) Implemented PasteTransform suite, Opt+Return transforms, and Cmd+J Jump to Context (12/12 passing tests)
