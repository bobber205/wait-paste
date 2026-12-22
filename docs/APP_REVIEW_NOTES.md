# PasteDeck — Mac App Store Review Notes

## Summary
PasteDeck is a local-first macOS clipboard shelf with **zero third-party dependencies**, **zero analytics**, and **Data Not Collected**.

## Direct Paste & Accessibility (Guideline 2.4.5)
- **Direct Paste is optional and OFF by default** in **Settings → General**.
- PasteDeck works **100% standalone** with zero Accessibility permission required via:
  - **Copy to Clipboard & Dismiss** (click a card or press `Return`, then press `⌘V` in any app)
  - **Drag-and-Drop** (drag any card directly from the shelf into Slack, Notes, Finder, or a browser)
- If a user explicitly opts into Direct Paste and denies Accessibility permission, PasteDeck never prompts on launch and gracefully falls back to Copy to Clipboard & Dismiss.

## Sandboxed OCR Helper (`WaitPasteOCRHelper`)
- Vision OCR (`VNRecognizeTextRequest`) runs in a short-lived out-of-process helper binary (`Contents/MacOS/WaitPasteOCRHelper`) signed with `com.apple.security.inherit` so CoreML/Neural Engine allocations are immediately reclaimed by macOS after each screenshot.

## How to Test
1. Launch **PasteDeck** (appears in the menu bar).
2. Copy 2–3 text snippets, a URL, and take a screenshot (`⇧⌃⌘4`).
3. Press **`⇧⌘V`** (or click the menu bar icon → **Open Shelf**).
4. Start typing immediately to search history (including text *inside* the screenshot via OCR).
5. Click a card or press **`Return`** to copy and dismiss (or drag a card into Notes/TextEdit).
6. Toggle **Paste Stack** on the right side of the shelf to queue sequential pastes.
7. Open **Settings (`⌘,`)** to preview **Appearance**, **Shortcuts**, and **Privacy**.
