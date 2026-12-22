---
id: WP-027
type: task
title: "Add drag-and-drop cards out of the shelf (images, text, URLs, files) for sandbox-friendly pasting"
feature: go-to-market
parent:
status: done
model: Gemini 4 Helium (Medium)
touches: [Sources/WaitPaste/ShelfView.swift]
owner: Gemini Helium (Medium)
branch:
pr: "https://github.com/bobber205/wait-paste"
blocked_on:
created: 2026-12-20
updated: 2026-12-21
---
## Why
Dragging a screenshot, code snippet, or URL directly from the shelf into Slack, Figma, or Finder works 100% inside the Mac App Store sandbox with zero Accessibility permissions.

## What
- Add `.onDrag` (`NSItemProvider`) to `ClipCardView` in `ShelfView.swift` exporting `public.png`, `public.html`, `public.utf8-plain-text`, or `public.file-url` as appropriate.

## Acceptance criteria
- [x] Dragging text, code, URL, image, and file cards out of the shelf drops cleanly into Slack, Notes, Finder, and browsers.

## Verification


## Notes


## Log
- 2026-12-20 (Gemini 4 Neon (Low)) Created.
- 2026-12-21 (Gemini Helium (Medium)) Added drag-and-drop NSItemProvider cards to ShelfView (v0.1.28)
