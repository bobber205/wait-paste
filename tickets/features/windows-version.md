---
id: windows-version
title: Windows Version
status: parked
created: 2026-12-16
updated: 2026-12-16
---
## Goal
Deliver a fast, native, local-first Windows 10/11 version of WaitPaste under `windows/` using C# / .NET 8 + WPF, achieving feature parity with macOS WaitPaste (zero subscriptions, zero telemetry).

## Scope
- **Architecture:** `windows/WaitPaste.sln` with `WaitPaste.Core` (portable .NET 8 class library: SQLite + FTS5 store, SHA-256 blob store, `ContentClassifier`, `TransformEngine`), `WaitPaste.App` (WPF desktop app with Win32 interop + WinRT OCR), and `WaitPaste.Core.Tests` (xUnit).
- **Storage:** `%LOCALAPPDATA%\WaitPaste\` (SQLite + FTS5 database + content-addressed image/file blobs).
- **Platform Parity:** Floating dark-glass shelf (`Ctrl+Shift+V`), type filter pills, Pinboards, background `Windows.Media.Ocr`, Paste Stack HUD, Quick Look (`Space`), inline edit (`Ctrl+E`), Transform on Paste (`Alt+Enter`), Slack-aware RTF paste, privacy/password-manager exclusions, Preferences + Mute copy sound toggle.
- **Distribution:** GitHub Actions `windows-latest` builds (`win-x64` / `win-arm64`), installer + portable zip on GitHub Releases, `winget` manifest, and hourly in-app auto-updater.

## Notes
- macOS and Windows share the same repository (`bobber205/wait-paste`) and release cadence; keep `WaitPaste.Core` free of WPF/Win32 dependencies so unit tests run cleanly on both macOS and Windows via `dotnet test`.
