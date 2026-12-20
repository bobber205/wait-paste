---
id: WP-024
type: task
title: "Add GitHub Actions Windows build, installer/portable packaging, winget manifest, and in-app AutoUpdater"
feature: windows-version
parent:
status: dropped
model: Gemini 4 Helium (Medium)
touches: [.github/workflows/, windows/packaging/, windows/src/WaitPaste.App/Services/, README.md]
owner:
branch:
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-20
---
## Why
Windows users need a frictionless install and update story matching macOS WaitPaste's Homebrew + DMG + auto-updater experience.

## What
- Add `.github/workflows/windows-build.yml` (`windows-latest`) to run `dotnet test`, publish self-contained `win-x64` (and `win-arm64`) binaries, package a portable `.zip` and an Inno Setup installer (`WaitPaste-Setup-<version>.exe`), and upload artifacts on releases/tags.
- Add `windows/packaging/` with the Inno Setup `.iss` script and a `winget` manifest template (`bobber205.WaitPaste`).
- Implement `AutoUpdater` in `WaitPaste.App` that checks GitHub Releases (`bobber205/wait-paste`) hourly (and on-demand via tray/Preferences), compares semver, downloads the new installer/zip, and applies the update cleanly.
- Update `README.md` with a **Windows Install** section (`winget` + GitHub Releases installer/portable).

## Acceptance criteria
- [ ] GitHub Actions `windows-latest` workflow builds, tests, and produces `WaitPaste-Setup-<version>.exe` and `WaitPaste-win-x64-portable.zip`.
- [ ] `winget` manifest template is valid and documented in `windows/packaging/`.
- [ ] In-app `AutoUpdater` detects newer GitHub Releases, notifies the user, and updates cleanly.
- [ ] `README.md` documents Windows installation and keyboard shortcuts alongside macOS.

## Verification
Run GitHub Actions workflow on a PR/tag, install the generated `.exe` on Windows 11, and verify **Check for Updates…** against a GitHub Release.


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-20 (Gemini Helium (Medium)) Put on hold / out of consideration for now.
