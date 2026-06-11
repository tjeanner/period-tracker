---
title: "Period Tracker — Product Brief"
status: draft
created: 2026-06-10
updated: 2026-06-10
---

# Product Brief: Period Tracker
*[Working title — final name to be confirmed before release]*

## Executive Summary

Period tracking is a basic health practice: understanding one's cycle, anticipating its patterns, and noticing changes in mood, energy, and physical symptoms. Yet every widely used app for this purpose treats intimate health data as a revenue stream — selling it to data brokers, sharing it with advertising networks, or locking it behind subscription paywalls. The 2021 FTC settlement against Flo and the 2025 California jury verdict against Meta confirmed these are not hypothetical risks — they are documented harms.

Period Tracker is a free, open-source mobile app for Android, iOS, and F-Droid that gives people a capable, private-by-design alternative. All data is stored locally and encrypted on-device; the app requires no internet permission — a verifiable architectural guarantee, not a policy promise. It is built and maintained by a solo developer, offered at no cost, with no advertising and no monetisation of any kind.

The project exists because a simple, capable, respectful period tracker should be freely available to everyone. It is not.

## The Problem

The dominant period tracking apps — Flo (43+ million users) and Clue — are cloud-connected, account-required products that collect sensitive health data at scale. Flo shared period dates, sexual activity, and pregnancy status with Facebook, Google, and marketing platforms for years while explicitly promising users it would not. Post-Roe, this is not only a privacy concern — health app data can be subpoenaed in abortion-related prosecutions, and cloud-based architectures are legally obligated to comply.

Privacy-first alternatives exist but are incomplete. No existing option cleanly combines reliable predictions, rich symptom logging, polished cross-platform UX, and true F-Droid distribution.

## The Solution

Period Tracker is a Flutter app shipping on iOS, Android, and F-Droid (with a Google-services-free build). It requires no account, no internet connection, and no permissions beyond local storage. Cycle data is stored encrypted on-device; the app can be locked with a PIN, password, or biometric authentication.

The core loop:

- **Log** the start and end of a cycle; optionally log bleeding intensity and associated symptoms at the same time
- **Track** symptoms at any point: mood, cramps, headaches, acne, appetite changes, and free-form physical or emotional notes
- **See** predictions for the next cycle, fertility window, and patterns in cycle length over time
- **Visualise** trends in cycle regularity, symptom pattern correlations with cycle phase, and potential irregularities
- **Set reminders** for medications, supplements, or cycle events (start, end, ovulation) with configurable lead times (2 h, 6 h, 12 h, 1 day, 3 days before) — entirely optional; permission requested only if the user enables them

The app ships in English and French; F-Droid distribution ensures de-Googled Android users can install and update it outside the Play Store ecosystem.

## What Makes This Different

**No internet permission.** Not "we don't use it" — the app requests no network access. Verifiable via Exodus Privacy or any permission auditing tool. Data cannot leave the device through the app.

**Free, permanently.** No ads, no premium tier, no subscription. The developer accepts this as a cost, not a trade-off.

**Open source.** The code is public. Trust through transparency, not through policy.

**F-Droid native.** A first-class F-Droid build (no proprietary Google services) for the de-Googled Android community — a platform with only three period trackers today, all significantly limited.

**Calendar-based predictions, no friction.** No basal body temperature required. Predictions derive from cycle start and end dates alone — the method most users will actually maintain.

**Cross-platform parity.** iOS, Android, and F-Droid users receive the same feature set.

## Who This Serves

**Primary — the cycle-aware user.** Adults who want to understand their body: when their period will arrive, how their cycle has been shifting, whether mood or energy patterns correlate with cycle phase. They may not have a specific fertility goal. They have likely used Flo or Clue and felt uneasy — or already know what those apps do with their data and are looking for something better.

**Secondary — the TTC/TTA user.** People tracking for conception or natural contraception who need fertility window predictions and consistent cycle data. Their needs are met by V1 features; deeper fertility-specific tooling is not planned.

**Notable sub-segment:** F-Droid users and privacy-conscious Android users who have de-Googled their devices. This group has almost no viable options today and actively seeks apps that meet exactly these criteria.

## Success Criteria

- App available on App Store, Play Store, and F-Droid at launch
- Zero data transmitted off-device — verifiable by community inspection of the open-source codebase
- Listed on Privacy Guides or an equivalent trusted community recommendation resource
- Adopted and discussed positively in privacy-conscious communities (F-Droid forums, Privacy Guides, r/privacy)
- Users report it as a viable replacement for their previous period app

## Scope

**V1 — In:**
- Cycle logging: start/end dates, bleeding intensity
- Symptom logging: mood, cramps, headaches, acne, appetite, free-form notes
- Predictions: next cycle start, fertility window, cycle length variation over time
- Data visualisation: cycle regularity trends, symptom pattern overlays, irregularity flags
- Optional notifications: medication/supplement reminders; cycle event alerts with configurable lead times
- App lock: PIN, password, biometric authentication
- Local encrypted storage; no internet permission required
- F-Droid build (no Google services)
- Languages: English, French
- Platform coverage: supports >90% of active Android and iOS versions at time of release

**Deferred to V2:**
- Data export / import (encrypted local backup)
- Chronic condition tracking depth (endometriosis, PCOS, PMDD)
- Community translations in many additional languages

## Vision

In two to three years, Period Tracker is the reference privacy-first period tracker — recommended by Privacy Guides, cited by digital rights organisations, and maintained by an active open-source community. V2 introduces encrypted local backup and deeper support for chronic conditions. Community translators have extended it beyond English and French. It stands as evidence that an essential health tool can be built and maintained without monetising the people who use it.
