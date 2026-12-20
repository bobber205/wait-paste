---
id: WP-017
type: task
title: "Implement Win32 ClipboardMonitor, privacy exclusion, global hotkey, and SendInput PasteService"
feature: windows-version
parent:
status: dropped
model: Gemini 4 Neon (Low)
touches: [windows/src/WaitPaste.App/Services/, windows/src/WaitPaste.App/Interop/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-16
updated: 2026-12-20
---
## Why
WaitPaste needs reliable, low-overhead Windows clipboard capture that respects password managers and concealed clipboard formats, a global hotkey to summon the shelf, and seamless direct pasting back into the previously active app.

## What
- Implement `ClipboardMonitor` using Win32 `AddClipboardFormatListener` (`WM_CLIPBOARDUPDATE`) on a message-only window (`HWND_MESSAGE`) — zero polling overhead.
- Capture text, RTF, HTML, DIB/PNG images, and `CF_HDROP` file lists, plus foreground source app name/icon via `GetForegroundWindow` + process metadata.
- Honor Windows privacy clipboard formats (`ExcludeClipboardContentFromMonitorProcessing`, `CanIncludeInClipboardHistory`) and default ignored password managers (`1Password`, `Bitwarden`, `KeePass`, `KeePassXC`, `LastPass`).
- Implement `HotkeyManager` via Win32 `RegisterHotKey` (default `Ctrl+Shift+V`, configurable).
- Implement `PasteService`: restore previous foreground window, write selected item to clipboard (suppressing self-capture), and synthesize `Ctrl+V` via `SendInput`. Support plain-text paste (`Shift+Enter`) and Slack-aware RTF formatting when pasting into Slack.

## Acceptance criteria
- [ ] Copying text, images, or files in any Windows app is captured immediately via `WM_CLIPBOARDUPDATE` without polling.
- [ ] Items from ignored password managers or marked with `ExcludeClipboardContentFromMonitorProcessing` are skipped.
- [ ] Global hotkey (`Ctrl+Shift+V`) triggers shelf toggle from any app.
- [ ] `PasteService` pastes directly into the previously focused window (including plain-text mode and Slack-aware RTF) without re-recording the pasted item as a duplicate.

## Verification
Manual test on Windows 10/11 across Notepad, VS Code, Chrome, Slack, and a password manager.


## Notes


## Log
- 2026-12-16 (Gemini 4 Neon (Low)) Created.
- 2026-12-20 (Gemini Helium (Medium)) Put on hold / out of consideration for now.
