# PasteDeck Privacy Policy

**Effective Date:** December 21, 2026

PasteDeck is built to be **100% local-first and private**.

## Data Collection
**PasteDeck does not collect, transmit, sell, or share any personal data.**

- All clipboard history, Pinboards, screenshots, OCR text, and settings are stored exclusively on your Mac inside your local Application Support folder.
- PasteDeck includes **zero** analytics, telemetry, crash-reporting, advertising, or third-party tracking SDKs.
- PasteDeck has **zero** third-party SwiftPM dependencies.

## Password Managers & Sensitive Content
PasteDeck automatically ignores concealed, transient, and auto-generated clipboard items (such as entries marked by `org.nspasteboard.ConcealedType` or `TransientType`), as well as known password managers (1Password, Bitwarden, Apple Passwords) and any extra bundle IDs you add in **Settings → Privacy**.

## Out-of-Process Vision OCR
Text recognition for copied screenshots runs locally on your Mac using Apple's Vision framework inside a short-lived helper process (`WaitPasteOCRHelper`). No images or extracted text ever leave your device.

## Support & Contact
For questions or support, please open an issue on the PasteDeck support page or contact the developer via the App Store listing.
