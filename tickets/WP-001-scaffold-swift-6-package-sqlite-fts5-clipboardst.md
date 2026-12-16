---
id: WP-001
type: task
title: "Scaffold Swift 6 package, SQLite FTS5 ClipboardStore, blob storage, and Swift Testing suite"
feature: core-engine-and-mvp-shelf
parent:
status: done
model: Gemini 4 Neon (Low)
touches: [Package.swift, Sources/WaitPasteCore/, Tests/WaitPasteTests/]
owner: Gemini 4 Neon (Low)
branch: ticket/WP-001-scaffold-swift-6-package
pr: "https://github.com/bobber205/wait-paste/pull/1"
blocked_on:
created: 2026-12-16
updated: 2026-12-16
---
## Why
Establish a zero-dependency Swift 6 package with a fast local SQLite + FTS5 database and content-addressed blob store.

## What


## Acceptance criteria
- [x] `Package.swift` uses `swift-tools-version: 6.0`, `.macOS(.v14)`, `WaitPasteCore`, `WaitPaste`, and `WaitPasteTests` targets.
- [x] `ClipboardStore` stores items in SQLite with FTS5 full-text search, deduplication (bumping re-copied items), retention pruning, and SHA-256 blob storage.
- [x] `swift test` passes with unit tests covering insert, dedup, FTS5 search, blob round-trip, and retention pruning.

## Verification


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-16 (Gemini 4 Neon (Low)) Claimed on ticket/WP-001-scaffold-swift-6-package.
- 2026-12-16 (Gemini 4 Neon (Low)) Scaffolded Swift 6 package, SQLite FTS5 ClipboardStore, SHA-256 BlobStore, and 5 passing Swift Testing tests
