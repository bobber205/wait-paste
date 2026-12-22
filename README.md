<p align="center">
  <img src="docs/assets/icon.png" alt="WaitPaste app icon" width="108">
</p>

<h1 align="center">PasteDeck</h1>

<p align="center">
  <strong>A fast, native, local-first macOS clipboard manager inspired by Paste — zero subscriptions, zero telemetry, zero third-party dependencies.</strong>
</p>

<p align="center">
  <strong>Coming soon to the Mac App Store ($14.99 once · $9.99 launch).</strong>
</p>

<p align="center">
  <a href="#install"><strong>🍺 Install with Homebrew (Best)</strong></a>
  &nbsp;·&nbsp;
  <a href="https://github.com/bobber205/wait-paste/releases/latest/download/WaitPaste.dmg">Download DMG (macOS 14+)</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/bobber205/wait-paste/releases/latest">Latest Release</a>
  &nbsp;·&nbsp;
  <a href="docs/SPEC.md">Spec</a>
</p>

![WaitPaste Bottom Shelf](docs/assets/mockup-shelf.png)

---

## Features

- **Floating Dark-Glass Shelf (`⇧⌘V`)** — Opens over full-screen apps and Spaces on your active monitor without switching desktops. Just start typing anywhere to search immediately.
- **Instant Type Filtering (`⌃1`–`⌃4` & `Tab`)** — Jump straight to **Clipboard**, **Code**, **Text**, or **Screenshots**, plus secondary filters for Links, Images, and Files.
- **Pinboards (`⌘[` / `⌘]` & `⌘P`)** — Keep permanent collections like **Snippets** and **Links** that never expire with history pruning.
- **Out-of-Process Vision OCR** — Automatically reads text inside copied screenshots in a short-lived helper process (`WaitPasteOCRHelper`) so you can search words *inside* an image with zero lingering Vision RAM overhead.
- **Paste Stack (Sequential Multi-Paste)** — Copy multiple fields in a row, then paste them one by one from a floating `NEXT · ⌘V` HUD (click any item or press **Paste Next**).
- **Quick Look & Inline Edit** — Press **`Space`** for an expanded preview or **`⌘E`** to edit text before pasting.
- **Rich HTML/RTF & Slack-Aware Paste (`⌥Return`)** — Preserves bullets, bold, italics, and inline code from browsers straight into Slack (`⇧Return` for plain text), plus Transform on Paste (trim, unwrap lines, pretty-print JSON, base64-decode, slugify, wrap in code fences).
- **Local-First & Private** — Stored locally in SQLite + FTS5 (`~/Library/Application Support/WaitPaste/`). Automatically ignores password managers (1Password, Bitwarden, Apple Passwords) and concealed/transient clipboard items.
- **Customizable & Auto-Updating** — Pick your copy sound (6 built-in sounds + Mute), menu bar icon, and dock edge in **Preferences (`⌘,`)**. Checks for updates automatically every hour and installs them in the background.

![WaitPaste Paste Stack HUD](docs/assets/mockup-paste-stack.png)

---

## Install

**PasteDeck** *(formerly WaitPaste)* is moving exclusively to the **Mac App Store** (`$14.99` once · `$9.99` launch promo · **zero subscriptions**). The free Homebrew cask (`bobber205/tap/wait-paste`) has been retired.

### Direct DMG Download
1. Download the latest DMG: **[WaitPaste.dmg](https://github.com/bobber205/wait-paste/releases/latest/download/WaitPaste.dmg)**
2. Open `WaitPaste.dmg` and drag **WaitPaste** into **Applications**.
3. **First launch** *(not App Store notarized)*:
   - Right-click **WaitPaste** in **Applications** → **Open** → **Open**
   - *(Or open **System Settings → Privacy & Security** and click **Open Anyway**.)*
4. **Enable direct pasting** *(optional, recommended)*:
   - Open **WaitPaste → Preferences (`⌘,`) → Open Accessibility Settings…** and toggle **WaitPaste** **ON** so pressing `Return` or double-clicking pastes directly into your active app.
   - *(If pasting ever stops working after an update on another Mac, remove the old WaitPaste entry with `−` and re-add it with `+`.)*

| 1. First Launch (`Open Anyway`) | 2. Enable Direct Pasting (`Accessibility`) |
| :---: | :---: |
| <img src="docs/assets/guide-open-anyway.png" alt="System Settings Privacy & Security Open Anyway" width="380"> | <img src="docs/assets/guide-accessibility.png" alt="System Settings Accessibility WaitPaste ON" width="380"> |

---

## Keyboard Shortcuts

| Shortcut | Action |
|---|---|
| `⇧⌘V` | Open / close WaitPaste shelf |
| `←` / `→` | Navigate cards |
| `Return` | Paste selected card |
| `⇧Return` | Paste as plain text |
| `⌥Return` | Transform & paste |
| `⌘1` – `⌘9` | Instant-paste visible card #1–#9 |
| `Space` | Quick Look preview |
| `⌘E` | Inline edit text |
| `⌘P` | Pin / unpin to Pinboard |
| `⌘[` / `⌘]` | Switch Pinboard tabs |
| `⌃1` – `⌃4` | Filter: All / Code / Text / Screenshots |
| `Tab` / `⇧Tab` | Cycle primary filters |
| `⌘J` | Jump to chronological context |
| `⌘⌫` | Delete selected card |
| `Esc` | Clear search/filter, then close shelf |

---

## Build from Source

Requires macOS 14+ and Apple's Command Line Tools (Swift 6):

```sh
swift test            # run unit tests
./build.sh            # build dist/WaitPaste.app
./package-dmg.sh      # build dist/WaitPaste.dmg
```
