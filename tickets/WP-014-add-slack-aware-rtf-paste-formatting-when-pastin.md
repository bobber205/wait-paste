---
id: WP-014
type: task
title: Add Slack-aware RTF paste formatting when pasting into Slack
feature: paste-stack-transforms-and-distribution
parent:
status: in-progress
model: Gemini 4 Hydrogen (Medium)
touches: [Sources/WaitPasteCore/, Sources/WaitPaste/, Tests/WaitPasteTests/]
owner: Gemini 4 Neon (Low)
branch: ticket/WP-014-slack-rtf-paste
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
When pasting formatted text, links, or code into Slack, macOS apps often paste broken formatting or raw markup; detecting Slack as the frontmost app lets WaitPaste write clean Slack-compatible RTF/HTML to NSPasteboard.

## What


## Acceptance criteria
- [ ] `PasteService` detects when the target frontmost application is Slack (`com.tinyspeck.slackmacgap`).
- [ ] When pasting into Slack, converts/normalizes rich text, links, lists, and code blocks into clean Slack-compatible RTF (`public.rtf`) and plain-text fallback on `NSPasteboard`.
- [ ] Preserves Shift+Return plain-text override even when pasting into Slack.
- [ ] Unit tests cover Slack RTF conversion for bold/italic, links, bulleted lists, and code blocks.

## Verification


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-16 (Gemini 4 Neon (Low)) Claimed on ticket/WP-014-slack-rtf-paste.
