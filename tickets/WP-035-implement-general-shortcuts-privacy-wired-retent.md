---
id: WP-035
type: task
title: "Implement General, Shortcuts, Privacy (wired retentionDays/maxItems/ignoredApps + Data Not Collected badge), and Updates tabs"
feature: preferences-redesign
parent:
status: done
model: Gemini 4 Helium (Medium)
touches: [Sources/WaitPaste/PreferencesView.swift, Sources/WaitPaste/ClipboardMonitor.swift]
owner: Gemini Helium (Medium)
branch:
pr: "https://github.com/bobber205/wait-paste"
blocked_on:
created: 2026-12-20
updated: 2026-12-20
---
## Why
Every remaining setting should look polished and actually be enforced at runtime (especially `ignoredApps` in `ClipboardMonitor`).

## What
- **General tab:** Launch at Login (`SMAppService`), Copy Build Info card, and Accessibility Settings shortcut (clearly labeled optional).
- **Shortcuts tab:** Crisp keycap reference (`⇧⌘V`, `⌃1`–`⌃4`, `Tab`, `Space`, `⌘E`, `⌥Return`, `⇧Return`, `⌘P`, `⌘[` / `⌘]`, `⌘J`, `⌘⌫`).
- **Privacy tab:** `retentionDays` and `maxItems` controls, `ignoredApps` editor wired into `ClipboardMonitor` / `PrivacyFilter`, and an emerald **`Data Not Collected · 100% Local`** badge.
- **Updates tab:** Auto-install toggle, Check for Updates button, and version metadata.

## Acceptance criteria
- [ ] All 5 tabs render cleanly with dark-glass `PrefsCard` styling.
- [ ] `ClipboardMonitor` reads comma-separated `ignoredApps` from `UserDefaults` and passes them to `PrivacyFilter`.

## Verification


## Notes


## Log
- 2026-12-20 (Gemini Helium (Medium)) Created.
- 2026-12-20 (Gemini Helium (Medium)) Shipped in v0.1.25 Concept 1 Preferences redesign
