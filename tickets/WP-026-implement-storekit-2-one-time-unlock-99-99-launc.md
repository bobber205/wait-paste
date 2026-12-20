---
id: WP-026
type: task
title: "Implement StoreKit 2 one-time unlock ($14.99 / $9.99 launch) with Free Trial / Demo Mode"
feature: go-to-market
parent:
status: todo
model: Gemini 4 Neon (Low)
touches: [Sources/WaitPaste/]
owner:
branch:
pr:
blocked_on:
created: 2026-12-20
updated: 2026-12-20
---
## Why
Offering a free download with a generous trial/demo mode and a single non-consumable StoreKit 2 unlock ($14.99 standard, $9.99 2-week launch) converts significantly better than paid-upfront MAS listings while keeping zero subscriptions.

## What
- Implement a lightweight StoreKit 2 manager (`#if APP_STORE`) for a single non-consumable product (`waitpaste.pro.lifetime`).
- Support a 14-day full-feature trial (or 25-clip demo cap) with a clean, non-nagging unlock sheet and Restore Purchases button.

## Acceptance criteria
- [ ] StoreKit 2 purchase, restore, and entitlement check work in StoreKit Testing configuration.
- [ ] Direct/Homebrew builds bypass StoreKit completely.

## Verification


## Notes


## Log
- 2026-12-20 (Gemini 4 Neon (Low)) Created.
