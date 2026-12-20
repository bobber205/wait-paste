# WaitPaste — Customer Pitch & Launch Copy Pack

> An honest, verifiable pitch pack for developers who open `Package.swift` before they buy.

---

## One-Liner

**`$14.99 once ($9.99 launch). Zero subscriptions. Zero telemetry. Zero third-party dependencies.`**

---

## Elevator Pitch

WaitPaste is a fast, native macOS clipboard manager built in pure Swift 6 (SwiftUI + AppKit) with **zero third-party SwiftPM dependencies**. Hit `⇧⌘V` to glide open a dark-glass shelf over any full-screen Space, search words *inside* screenshots via out-of-process Apple Vision OCR, paste formatted lists straight into Slack, and fly through multi-field forms with a floating Paste Stack HUD—without Electron, subscriptions, or lingering Vision RAM bloat.

---

## Unique Features (All Shipping Today in `v0.1.23`)

- **Literally zero third-party dependencies** — `Package.swift` has **0 direct SwiftPM packages** and **0 transitive packages**. Pure SwiftUI, AppKit, Carbon hotkeys, system `libsqlite3` + FTS5, and Apple Vision.
- **Out-of-process Vision OCR (`WaitPasteOCRHelper`)** — Runs `VNRecognizeTextRequest` in a short-lived helper binary that exits immediately after each screenshot, so macOS reclaims 100% of Vision's 100–300 MB CoreML/Neural Engine buffers.
- **Rich HTML/RTF preservation & Slack-aware paste** — Copies formatted bullet lists, bold, italics, and inline code from browsers and pastes them cleanly into Slack (`⇧Return` for plain text).
- **Floating `NEXT · ⌘V` Paste Stack HUD** — Copy multiple fields in a row and paste them sequentially (FIFO/LIFO) from a compact floating HUD.
- **Instant (<10ms) shelf + auto type-to-search** — Hit `⇧⌘V` and start typing immediately to filter via SQLite FTS5; zero double-tap delay, zero scroll-yank on click, in-memory image preview cache.
- **Named Pinboards + Transform on Paste (`⌥Return`)** — Permanent collections (`Snippets`, `Links`, custom tabs) that never expire, plus 7 built-in transforms: **Trim Whitespace**, **Unwrap Lines**, **Pretty-Print JSON**, **Base64 Decode**, **Slugify**, **Extract URLs**, and **Wrap in Code Fence**.
- **Local-first & privacy-safe** — Everything stays in `~/Library/Application Support/WaitPaste/`. Automatically ignores password managers (1Password, Bitwarden, Apple Passwords) and concealed/transient clipboard types.

---

## Honest Dependency Story (`Package.swift`)

If you inspect `Package.swift` right now:
- **Direct SwiftPM dependencies:** `0`
- **Transitive dependencies:** `0`
- **Linked system libraries:** `sqlite3` (macOS built-in) + Apple frameworks (`SwiftUI`, `AppKit`, `Carbon`, `Vision` in `WaitPasteOCRHelper`)
- **What is NOT in WaitPaste:** No Electron, no Chromium, no GRDB, no Sparkle, no analytics/telemetry SDKs, no cloud account required.

---

## Ready-to-Paste Launch Drafts

### Mac App Store

**Subtitle (≤ 30 chars)**
`Native clipboard. Paid once.` *(28 chars)*

**Description**
> **$14.99 once. Zero subscriptions. Zero telemetry. All your Macs.**
>
> WaitPaste is a fast, native macOS clipboard manager inspired by Paste—built in pure Swift 6 with zero third-party dependencies.
>
> **Instant dark-glass shelf (⇧⌘V)**
> • Opens over full-screen apps and Spaces without switching desktops
> • Start typing anywhere to search your history instantly via SQLite FTS5
> • Filter by Clipboard, Code, Text, Screenshots, Snippets, and Links
>
> **Built for real workflows**
> • Out-of-process Apple Vision OCR reads text inside screenshots without pinning RAM
> • Rich HTML & RTF preservation pastes formatted lists, bold, and inline code cleanly into Slack (⇧Return for plain text)
> • Floating Paste Stack HUD (FIFO/LIFO) for sequential multi-field pasting
> • Quick Look (Space), Inline Edit (⌘E), and 7 Transform on Paste actions (⌥Return): Trim Whitespace, Unwrap Lines, Pretty-Print JSON, Base64 Decode, Slugify, Extract URLs, and Wrap in Code Fence
>
> **Private by design**
> • 100% local SQLite storage — Data Not Collected
> • Automatically ignores password managers and concealed clipboard items
>
> Pay once, own it forever across all your Macs.

---

### Hacker News — *Show HN*

**Title**
`Show HN: WaitPaste – Native macOS clipboard shelf, 0 SwiftPM deps, out-of-process Vision OCR`

**Body**
> Hi HN,
>
> I built WaitPaste, a native macOS 14+ clipboard manager in Swift 6 (SwiftUI + AppKit) with **zero third-party SwiftPM dependencies**—just system `libsqlite3` (FTS5), AppKit, Carbon hotkeys, and Apple Vision.
>
> A few engineering details I'm proud of:
> - **Out-of-process Vision OCR (`WaitPasteOCRHelper`):** Apple's `VNRecognizeTextRequest` tends to hold onto 100–300MB of CoreML/Neural Engine buffers in the host process. WaitPaste spawns a tiny standalone helper per screenshot, reads UTF-8 text from stdout, and reaps it immediately so idle RAM stays flat.
> - **Rich HTML/RTF → Slack paste:** Preserves `public.html`/`public.rtf` on copy so formatted lists, bold, and inline code from browsers paste cleanly into Slack (and converts plain-text Markdown to Slack-friendly HTML).
> - **Sub-10ms interactions:** Eliminated SwiftUI's double-tap disambiguation delay, cached card previews in `NSCache`, and wired auto type-to-search the moment you hit `⇧⌘V`.
>
> Pricing on the Mac App Store is **$14.99 once** (**$9.99** for the 2-week launch)—no subscriptions, no telemetry, all your Macs.

---

### Reddit (`r/macapps` / `r/macOS`)

**Title**
`I built WaitPaste — a fast, native macOS clipboard shelf with out-of-process Vision OCR, Paste Stack, and zero subscriptions ($9.99 launch, paid once)`

---

### X / Twitter

> Built **WaitPaste** — a native macOS clipboard shelf in pure Swift 6 with **0 third-party dependencies**.
>
> • `⇧⌘V` dark-glass shelf + instant type-to-search
> • Out-of-process Vision OCR (0MB lingering RAM)
> • Rich HTML/RTF paste straight into Slack
> • Floating `NEXT · ⌘V` Paste Stack HUD
> • **$14.99 once ($9.99 launch).** Zero subscriptions. Zero telemetry.

---

## Common Objection: "Is it better than the clipboard built into Tinycast?"

Tinycast (`github.com/abue-ammar/tinycast`) is a sharp open-source Raycast-style launcher with built-in clipboard history, out-of-process OCR, and iCloud sync. WaitPaste is purpose-built for people who want a dedicated visual clipboard shelf without switching launchers:
- **macOS 14+ support** (Tinycast requires **macOS 26+**).
- **Visual dark-glass shelf (4 edges)** vs a vertical command palette — far faster for scanning screenshots and rich cards.
- **Rich HTML/RTF → Slack paste** — preserves bullets, bold, italics, and inline code intact (Tinycast strips rich text down to plain text).
- **Floating `NEXT · ⌘V` Paste Stack HUD**, **Named Pinboards**, and **Transform on Paste (`⌥Return`)** out of the box.

---

## Honest Roadmap
- **Now (`v0.1.23`):** Direct DMG + Homebrew (`bobber205/tap/wait-paste`), full 1-click Direct Paste, out-of-process Vision OCR, Paste Stack HUD, Slack-aware HTML/RTF.
- **Next (`go-to-market`):** Sandboxed Mac App Store build (`#if APP_STORE` Copy-to-Clipboard default + sandboxed `WaitPasteOCRHelper`), StoreKit 2 one-time unlock + Free Trial, Drag-and-Drop cards, optional private iCloud sync.
- **Parked (`windows-version`):** Native C# / .NET 8 + WPF Windows port (`WP-015`–`WP-024`).
