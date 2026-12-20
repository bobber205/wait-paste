---
id: WP-015
type: task
title: "Scaffold .NET 8 WPF solution, SQLite FTS5 ClipboardStore, blob storage, and xUnit test suite"
feature: windows-version
parent:
status: dropped
model: Gemini 4 Neon (Low)
touches: [windows/WaitPaste.sln, windows/src/WaitPaste.Core/, windows/tests/WaitPaste.Core.Tests/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-20
---
## Why
Establish the .NET 8 solution structure under `windows/` with a platform-agnostic `WaitPaste.Core` library, SQLite + FTS5 clipboard database, content-addressed SHA-256 blob store, and xUnit test suite.

## What
- Create `windows/WaitPaste.sln` with:
  - `windows/src/WaitPaste.Core/WaitPaste.Core.csproj` (`net8.0`)
  - `windows/src/WaitPaste.App/WaitPaste.App.csproj` (`net8.0-windows10.0.19041.0`, `UseWPF=true`)
  - `windows/tests/WaitPaste.Core.Tests/WaitPaste.Core.Tests.csproj` (`net8.0`, xUnit)
- Implement `ClipboardItem`, `Pinboard`, `ContentKind` models matching macOS WaitPaste semantics.
- Implement `ClipboardStore` using `Microsoft.Data.Sqlite` with FTS5 full-text search (indexing text, URL, source app, and OCR text), deduplication (bumping re-copied items), retention pruning (never pruning pinned items), and `BlobStore` (SHA-256 content-addressed files under `%LOCALAPPDATA%\WaitPaste\blobs\`).

## Acceptance criteria
- [ ] `windows/WaitPaste.sln` builds cleanly (`WaitPaste.Core` and `WaitPaste.Core.Tests` build and pass `dotnet test` cross-platform; `WaitPaste.App` builds on Windows).
- [ ] `ClipboardStore` supports insert, dedup-on-recopy, FTS5 search, pinboard CRUD, item pinning, and retention pruning.
- [ ] `BlobStore` round-trips binary payloads by SHA-256 hash and cleans up unreferenced blobs on prune.
- [ ] xUnit tests cover insert, dedup, FTS5 search, pinboards, blob round-trip, and retention pruning.

## Verification
Run `dotnet test windows/tests/WaitPaste.Core.Tests/WaitPaste.Core.Tests.csproj`.


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-20 (Gemini Helium (Medium)) Put on hold / out of consideration for now.
