---
id: WP-030
type: task
title: "Enroll in Apple Developer Program ($99/yr), create App Store Connect record, and configure MAS signing certs"
feature: go-to-market
parent:
status: blocked
model: Gemini 4 Hydrogen (Low)
touches: [build.sh]
owner:
branch:
pr:
blocked_on: "Alex: Apple Developer Program enrollment (/yr)"
created: 2026-12-20
updated: 2026-12-20
---
## Why
Required prerequisite for Mac App Store publishing, StoreKit 2 one-time unlock, CloudKit sync, Developer ID notarization (removes Gatekeeper warning), and Apple Small Business Program (15% commission). Break-even at `$14.99` (15% SBP = `$12.74` net) is 8 sales/year.

## What
- Enroll in Apple Developer Program (`$99/year`).
- Register App ID (`local.alexwait.WaitPaste` or final reverse-DNS bundle ID) and create the App Store Connect record.
- Generate Apple Distribution / Mac Installer Distribution certificates and provisioning profile (plus Developer ID Application cert if keeping a notarized Direct build).
- Wire signing/provisioning into `build.sh` (or an Xcode project/archive target for MAS upload).

## Acceptance criteria
- [ ] Apple Developer Program membership active.
- [ ] App Store Connect record created with final bundle ID and non-consumable IAP `waitpaste.pro.lifetime`.
- [ ] Release build signs cleanly for MAS submission (and Developer ID if shipping Direct).

## Verification


## Notes


## Log
- 2026-12-20 (Gemini Helium (Medium)) Created.
