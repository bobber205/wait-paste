---
id: WP-016
type: task
title: "Port ContentClassifier (screenshot, code, URL, file, color, text) and TransformEngine to WaitPaste.Core"
feature: windows-version
parent:
status: dropped
model: Gemini 4 Helium (Medium)
touches: [windows/src/WaitPaste.Core/, windows/tests/WaitPaste.Core.Tests/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-20
---
## Why
Give the Windows version identical content classification and Transform-on-Paste capabilities as macOS WaitPaste, tested independently of the UI.

## What
- Port `ContentClassifier` to `WaitPaste.Core` to classify items into `Code`, `Text`, `Screenshot`, `Image`, `Link`, `File`, and `Color` (hex/RGB) using the same heuristics as macOS WaitPaste.
- Port `TransformEngine` to `WaitPaste.Core` with transforms: Trim whitespace, Unwrap lines, Pretty-print JSON, Base64 decode, Slugify, Uppercase/Lowercase, and Wrap in Markdown code fences.
- Add comprehensive xUnit tests for both `ContentClassifier` and `TransformEngine`.

## Acceptance criteria
- [ ] `ContentClassifier` accurately classifies code snippets, URLs, hex colors, file paths, screenshots vs general images, and plain text.
- [ ] `TransformEngine` implements all macOS WaitPaste text transforms cleanly and handles invalid inputs (e.g. malformed JSON/base64) gracefully.
- [ ] `dotnet test` passes with unit tests covering every classifier category and transform.

## Verification
Run `dotnet test windows/tests/WaitPaste.Core.Tests/WaitPaste.Core.Tests.csproj`.


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-20 (Gemini Helium (Medium)) Put on hold / out of consideration for now.
