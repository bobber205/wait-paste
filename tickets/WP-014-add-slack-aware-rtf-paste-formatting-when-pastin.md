---
id: WP-014
type: task
title: Add Slack-aware RTF paste formatting when pasting into Slack
feature: paste-stack-transforms-and-distribution
parent:
status: done
model: Gemini 4 Hydrogen (Medium)
touches: [Sources/WaitPasteCore/, Sources/WaitPaste/, Tests/WaitPasteTests/]
owner: Gemini 4 Neon (Low)
branch: ticket/WP-014-slack-rtf-paste
pr: "https://github.com/bobber205/wait-paste/pull/14"
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
When pasting formatted text, links, or code into Slack, macOS apps often paste broken formatting or raw markup; detecting Slack as the frontmost app lets WaitPaste write clean Slack-compatible RTF/HTML to NSPasteboard.

## What


## Acceptance criteria
- [x] `PasteService` detects when the target frontmost application is Slack (`com.tinyspeck.slackmacgap`).
- [x] When pasting into Slack, converts/normalizes rich text, links, lists, and code blocks into clean Slack-compatible RTF (`public.rtf`) and plain-text fallback on `NSPasteboard`.
- [x] Preserves Shift+Return plain-text override even when pasting into Slack.
- [x] Unit tests cover Slack RTF conversion for bold/italic, links, bulleted lists, and code blocks.

## Verification


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-16 (Gemini 4 Neon (Low)) Claimed on ticket/WP-014-slack-rtf-paste.
- 2026-12-16 (Gemini 4 Neon (Low)) Implemented SlackRTFFormatter and Slack-aware PasteService (17/17 passing tests)
