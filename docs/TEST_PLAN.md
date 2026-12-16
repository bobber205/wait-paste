# WaitPaste — Real-World Test Plan

Unit tests (`swift test`) verify core logic in isolation, but a macOS clipboard manager needs **real end-to-end testing** against the live pasteboard, WindowServer, Accessibility API, Vision OCR, and real apps like Slack and Safari.

## 1. Automated Live-System Smoke Script (No Manual Clicking)
Run against a temporary SQLite store + real `NSPasteboard` / Vision / `WaitPaste.app`:
1. **Launch & Menu Bar Check**:
   - Launch `/Applications/WaitPaste.app` and verify `pgrep -x WaitPaste` is alive and `LSUIElement` is active (no Dock icon).
   - Verify `MenuBarExtra` status item exists via Accessibility / `System Events` (`UI element` count in `process "WaitPaste"`).
2. **Real Clipboard Capture & Classification**:
   - Write plain text via `pbcopy` → verify `kind == "text"` in `waitpaste.sqlite`.
   - Write Swift/JSON code via `pbcopy` → verify `kind == "code"`.
   - Write URL via `pbcopy` → verify `kind == "url"`.
   - Trigger `screencapture -c -R 0,0,400,300` (real macOS clipboard screenshot) → verify `kind == "screenshot"` and PNG blob exists in `blobs/`.
   - Write `org.nspasteboard.ConcealedType` → verify `PrivacyFilter` ignores it (0 rows added).
3. **Real Vision OCR**:
   - Capture a screenshot of a window containing known text (e.g., `"WAITPASTE_OCR_TEST_99"`) → wait 2s → query `items_fts MATCH 'WAITPASTE_OCR_TEST_99'` and verify the screenshot row is returned.

## 2. Interactive UX & App-Integration Checklist
1. **Global Hotkey (`⇧⌘V`)**:
   - Press `⇧⌘V` from Safari, Cursor, and a full-screen window → shelf slides in on the **active monitor** without switching Spaces.
   - Press `Esc` once to clear search/filter, twice to dismiss.
   - Click outside the shelf → shelf dismisses cleanly.
2. **Filtering & Sorting**:
   - Press `⌃1` (`All`), `⌃2` (`Code`), `⌃3` (`Text`), `⌃4` (`Screenshots`), and `Tab` / `⇧Tab` → verify instant filtering.
   - Switch between `Recent`, `Grouped`, and `Most Pasted` → verify ordering updates immediately.
3. **Paste-Back & Accessibility**:
   - Select a card and press `Return` → pastes into the previously active app (verify `AXIsProcessTrusted()` behavior both with and without Accessibility permission).
   - Press `⇧Return` → pastes plain text only.
   - Press `⌘1`–`⌘9` → instant-pastes the corresponding card.
4. **Slack RTF Paste (`WP-014`)**:
   - Copy `- **Bold** and *italic* \`code\`` → paste into Slack (`com.tinyspeck.slackmacgap`) → verify rich formatting renders cleanly in Slack's composer, and `⇧Return` still pastes raw plain text.
5. **Pinboards & Quick Look**:
   - Press `⌘P` to pin a card, `⌘[` / `⌘]` to switch between `Clipboard`, `Snippets`, and `Links`.
   - Press `Space` for Quick Look preview and `⌘E` to edit text inline, then `⌘S` to save and verify FTS5 search finds the edited text.
6. **Paste Stack (`WP-009`)**:
   - Start Paste Stack from menu bar → copy 3 fields in order → verify floating `NEXT · ⌘V` HUD lists `1, 2, 3` → click **Paste Next** 3 times into a form → verify FIFO order and HUD auto-hides when empty.
7. **DMG Installer & Launch at Login**:
   - Mount `dist/WaitPaste.dmg`, drag `WaitPaste.app` to `Applications`, launch, enable **Launch at login** in Preferences (`⌘,`), and verify `SMAppService.mainApp.status == .enabled`.
