---
title: "Period Tracker — Product Requirements Document"
status: final
created: 2026-06-10
updated: 2026-06-10
---

# Period Tracker — PRD

> Working title. Final app name to be confirmed before release (see OQ-1).

## 1. Vision

A capable, private-by-design period tracker with no account, no data collection, and no internet permission — free, open source, and available to everyone, including de-Googled Android users.

The dominant period trackers have documented histories of selling intimate health data to advertisers and data brokers. A local-only alternative with verifiable privacy guarantees should be freely available to anyone who needs it. Period Tracker is that alternative.

## 2. The Problem

Period tracking apps handle uniquely sensitive health data — cycle dates, sexual activity, pregnancy intent — while operating under business models that monetise it. Flo settled with the FTC in 2021 for sharing this data with Facebook and Google without consent; a 2025 California jury held Meta liable for data it received from Flo. A 2025 BMC Women's Health study found ~73% of period apps still share health data with third parties.

Post-Dobbs, the stakes extend beyond commercial privacy. Cloud-based apps are legally obligated to comply with subpoenas; period data has been identified as discoverable evidence in abortion-related prosecutions. Local-only architecture is a structural protection, not a policy preference.

Privacy-first alternatives (Drip, Euki, Periodical, Bluemoon) exist but fall short: missing cross-platform parity, predictions gated on high-friction BBT input, iOS unavailability, or minimal feature sets. No existing option combines reliable predictions, rich symptom logging, polished cross-platform UX, and true F-Droid distribution.

## 3. Target Users

**Primary — the cycle-aware user.** An adult who wants to understand their body: when their next period arrives, how their cycle shifts, whether mood or energy patterns correlate with cycle phase. No specific fertility goal. Has likely used Flo or Clue and felt uneasy about, or already knows about, what those apps do with their data.

**Secondary — the TTC/TTA user.** Someone tracking for conception or natural family planning who needs fertility window predictions and consistent historical cycle data. V1 features meet their baseline needs; no deeper fertility-specific tooling is planned.

**Critical sub-segment — de-Googled Android user.** Has removed Google services from their device; installs exclusively from F-Droid. This group has almost no viable period tracker options today and actively seeks apps meeting exactly these criteria.

## 4. Success Metrics

| Metric | Target |
|--------|--------|
| Distribution | Available on App Store, Play Store, and F-Droid at V1 launch |
| Privacy verification | Zero network requests from the app — verifiable via Exodus Privacy and open-source review |
| Community trust | Listed on Privacy Guides or an equivalent trusted community resource |
| Community adoption | Positive discussion in F-Droid forums, Privacy Guides, r/privacy, and similar communities |
| User outcome | Users report Period Tracker as a viable replacement for their previous period app |

**Counter-metrics.** The product must not measure user engagement — doing so requires data collection that contradicts the privacy model. It must not position itself as a method of contraception (medical risk).

## 5. Features & Requirements

### F1 — Cycle Logging

The foundational data entry. A user records when their period starts and ends; this is the minimum input required for all predictions and visualisation.

| ID | Requirement |
|----|-------------|
| FR-001 | User can log the start date of a cycle |
| FR-002 | User can log the end date of a cycle |
| FR-003 | User can log bleeding intensity per day (scale: spotting / light / medium / heavy) |
| FR-004 | User can edit or delete any past cycle entry |
| FR-005 | A partial cycle (start date logged, end date not yet known) is valid and displayed as in-progress |

### F2 — Symptom Logging

Symptoms can be logged on any day — not only during menstruation. Multiple symptom types can be recorded on the same day.

| ID | Requirement |
|----|-------------|
| FR-006 | User can log mood (options: happy / neutral / sad / anxious / irritable) |
| FR-007 | User can log cramp intensity (none / mild / moderate / severe) |
| FR-008 | User can log headache presence |
| FR-009 | User can log acne presence |
| FR-010 | User can log appetite change (increased / decreased / unchanged) |
| FR-011 | User can add a free-form text note for physical or emotional observations |
| FR-013 | Past symptom entries can be edited or deleted |

### F3 — Predictions

Predictions derive from logged cycle history using a moving-average algorithm. No external API, internet connection, or user configuration is required. Predictions are based on cycle start and end dates only — no basal body temperature (BBT) or other physiological measurements are required or supported in V1.

| ID | Requirement |
|----|-------------|
| FR-014 | App predicts the next cycle start date based on the user's average cycle length |
| FR-015 | App displays a fertility window prediction centred around the estimated ovulation date |
| FR-016 | App shows cycle length variation (shortest, longest, average) across all logged cycles |
| FR-017 | At least one complete logged cycle is required before predictions are shown; the app communicates this clearly when data is insufficient |
| FR-018 | Predictions update automatically whenever new cycle data is logged |

### F4 — Visualisation

| ID | Requirement |
|----|-------------|
| FR-019 | A calendar view shows past cycle days, current cycle phase, and predicted future cycle days |
| FR-020 | Cycle phase (menstruation / follicular / ovulation window / luteal) is visually distinguished on the calendar |
| FR-021 | Symptom entries are accessible per day from the calendar view |
| FR-022 | A trend view shows cycle length per cycle over time `[ASSUMPTION: line or bar chart]` |
| FR-043 | A symptom phase overlay view shows how symptom occurrences (by type) distribute across cycle phases (menstruation / follicular / ovulation window / luteal), allowing the user to identify correlations between symptoms and cycle phase |
| FR-023 | A cycle is flagged as irregular when its length deviates by ≥7 days from the user's historical average `[ASSUMPTION: threshold — see Deferred Work]` |

### F5 — Notifications

Notifications are entirely opt-in. The system permission is requested only when the user enables their first notification, never on launch.

| ID | Requirement |
|----|-------------|
| FR-024 | User can create medication or supplement reminders with a name, recurrence, and configurable lead time (2 h / 6 h / 12 h / 1 day / 3 days before the scheduled time) |
| FR-025 | User can enable cycle event alerts for: predicted cycle start, predicted cycle end, predicted ovulation window |
| FR-026 | Lead time for cycle event alerts is configurable per alert: 2 h / 6 h / 12 h / 1 day / 3 days before the event |
| FR-027 | All notifications are scheduled locally on-device; no push notification service is used |
| FR-028 | System notification permission is requested only when the user enables their first notification |
| FR-029 | User can disable or delete any individual notification |

### F6 — App Lock

App lock is opt-in. When enabled, the user must authenticate to open the app.

| ID | Requirement |
|----|-------------|
| FR-030 | User can enable app lock from settings (disabled by default) |
| FR-031 | Supported authentication methods: PIN, alphanumeric password, biometric (Face ID / fingerprint) |
| FR-032 | If biometric authentication fails or is unavailable, the app falls back to PIN or password |
| FR-033 | App lock activates on launch and when the app returns from background after a user-configurable grace period (options: immediately / after 1 min / after 5 min) |

### F7 — First Launch Experience

| ID | Requirement |
|----|-------------|
| FR-034 | On first launch, the app displays a privacy explanation screen before the main interface |
| FR-035 | The privacy screen summarises the app's data model: local-only storage, no internet permission, no account, encrypted data |
| FR-036 | After acknowledging the privacy screen, the user proceeds directly to the main screen with no further setup |
| FR-037 | No account creation, email address, or personal data is collected or requested at any point |

### F8 — Info View

A dedicated, always-accessible section containing three components.

| ID | Requirement |
|----|-------------|
| FR-038 | **Privacy commitments**: plain-language statement of what data the app collects (none), how it is stored, and the no-internet-permission guarantee |
| FR-039 | **Developer manifesto**: explanation of why this project exists and the importance of privacy-first health tooling |
| FR-040 | **Bug reporting**: opens the project issue tracker in the system browser, since the app holds no internet permission and cannot make network requests directly `[ASSUMPTION: GitHub Issues URL via system url_launcher]` |
| FR-041 | Info view is accessible from the main navigation at all times |

## 6. Non-Functional Requirements

### NFR-1 — Privacy & Data Sovereignty

| ID | Requirement |
|----|-------------|
| NFR-001 | The app declares no internet permission in its manifest; this is a hard architectural constraint, not a configurable option |
| NFR-002 | All user data is stored locally on-device; no data is transmitted to any server, third party, or analytics service |
| NFR-003 | The app includes no third-party analytics, advertising, or tracking SDKs |
| NFR-004 | The open-source codebase enables independent community verification of NFR-001 through NFR-003 |

### NFR-2 — Health Disclaimer

| ID | Requirement |
|----|-------------|
| NFR-017 | The app's Info view and first-launch screen state clearly that it is not a medical device and must not be relied upon as a method of contraception |

### NFR-3 — Security

| ID | Requirement |
|----|-------------|
| NFR-005 | Local data is encrypted at rest (SQLCipher or equivalent) |
| NFR-006 | Encryption keys are managed via the device keychain (iOS) or Android Keystore |
| NFR-007 | The app does not write sensitive data to system logs |

### NFR-4 — Platform & Distribution

| ID | Requirement |
|----|-------------|
| NFR-008 | The app ships on iOS App Store, Google Play Store, and F-Droid at V1 launch |
| NFR-009 | A distinct F-Droid build variant is maintained; it contains no Google services (no Firebase, FCM, Play Services, or proprietary Google SDKs) |
| NFR-010 | Notifications in the F-Droid build use local scheduling only, with no FCM dependency |
| NFR-011 | The app supports ≥90% of active Android and iOS versions at time of release |
| NFR-012 | Feature parity is maintained across all three distribution channels |

### NFR-5 — Localisation

| ID | Requirement |
|----|-------------|
| NFR-013 | The app ships in English and French at V1 launch |
| NFR-014 | Language defaults to device locale; a manual override is available in settings |

### NFR-6 — Accessibility

| ID | Requirement |
|----|-------------|
| NFR-015 | The app conforms to WCAG 2.1 Level AA; this applies to colour contrast (≥4.5:1 for normal text, ≥3:1 for large text), touch target sizes (≥44×44pt iOS / ≥48×48dp Android), VoiceOver and TalkBack navigation, and text resizability up to 200% |
| NFR-016 | All interactive elements have accessible labels |

### NFR-7 — User Experience Quality

Privacy-first period trackers have consistently shipped with UI quality well below mainstream apps. This gap is a differentiator Period Tracker must close.

| ID | Requirement |
|----|-------------|
| NFR-020 | The app's visual design and interaction quality must be competitive with mainstream period tracking apps (Flo, Clue); UI quality is not sacrificed in favour of simplicity |
| NFR-021 | Navigation, layout, and typography follow platform conventions (Apple Human Interface Guidelines on iOS, Material Design on Android) |

### NFR-8 — Monetisation

| ID | Requirement |
|----|-------------|
| NFR-018 | The app is and remains free, with no advertising, no premium tier, and no subscription; this is a hard constraint, not a future trade-off |
| NFR-019 | The app requests no payment information and integrates no payment SDK |

## 7. Out of Scope — V2

- **Data export and import (encrypted local backup)** — deferred because a secure local backup path (encrypted file, device-to-device transfer without cloud) adds meaningful complexity to V1. This is the top pain point reported by users of privacy-first competitors; V2 should treat it as a priority.
  - **V1 constraint (see FR-038):** the Info view must disclose that no export or backup is available in V1.
- Chronic condition tracking depth: endometriosis, PCOS, PMDD-specific symptom sets
- Community translations beyond English and French
- **Panic mode / decoy screen** — a feature (as seen in Euki) allowing the user to hide the app's real content behind a decoy screen for high-risk situations (e.g. post-Dobbs threat model). Relevant given the privacy framing but out of scope for V1.
- **Irregularity detection threshold refinement** — the current ≥7-day threshold (FR-023) is a reasonable default. The clinical basis, edge cases (very short or long cycles, perimenopause), and whether users should be able to configure their own threshold should be revisited before V2 with user feedback and, if possible, clinical input.

## 8. Glossary

Terms used consistently throughout this document and downstream artifacts.

| Term | Definition |
|------|-----------|
| **Cycle** | The interval from the first day of menstruation to the day before the next menstruation starts. Cycle length = end day − start day + 1. |
| **Cycle phase — Menstruation** | Days of active bleeding within a cycle, from logged start to logged end date. |
| **Cycle phase — Follicular** | Days from end of menstruation to the start of the ovulation window. |
| **Cycle phase — Ovulation window** | Estimated 5-day fertile window ending on the predicted ovulation day (ovulation day = cycle start + average cycle length − 14). |
| **Cycle phase — Luteal** | Days from end of ovulation window to day before next predicted cycle start. |
| **Fertility window** | Synonym for ovulation window (FR-015). Displayed to the user as a date range. |
| **Irregular cycle** | A cycle whose length deviates by ≥7 days from the user's historical average cycle length (FR-023). Threshold subject to revision in V2. |
| **Average cycle length** | Rolling mean of all complete logged cycle lengths. Used as the basis for all predictions. |

## 9. Open Questions

| # | Question | Condition to resolve |
|---|----------|----------------------|
| OQ-1 | What is the final app name? | Before App Store / Play Store submission |

*OQ-2 through OQ-5 resolved during PRD finalisation (2026-06-10).*
