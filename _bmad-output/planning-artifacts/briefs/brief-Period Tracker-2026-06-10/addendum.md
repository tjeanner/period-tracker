# Addendum — Period Tracker Product Brief

## Competitive Landscape (Research digest, 2026-06-10)

### Privacy-first apps currently on F-Droid

| App | Platforms | Predictions | F-Droid | Notes |
|---|---|---|---|---|
| **Drip** | iOS, Android, F-Droid | Yes (sympto-thermal, BBT required) | Yes | Best-in-class privacy; crosses the friction line for casual users |
| **Periodical** | Android only | Yes (Knaus-Ogino) | Yes | Developers warn it should not be used for contraception |
| **Bluemoon** | Android only | No | Yes | Minimal; calendar-only, no predictions or logging |
| **Euki** | iOS, Android | No | No | Strong privacy; panic mode (decoy screen); no predictions |

### Mainstream apps (for contrast)

- **Flo**: 2021 FTC settlement for sharing health data with Facebook, Google, AppsFlyer without consent. 2025 California jury verdict found Meta liable for data received from Flo. Anonymous Mode introduced post-scandal. Not open source. Not F-Droid.
- **Clue**: German/EU GDPR governed; has refused US government data requests on record. Cloud-based; account required. Not open source. Not F-Droid. Better reputation than Flo but not local-only.

### Key user pain points in existing privacy-first trackers (from community research)

- Loss of data when changing devices — no backup path
- No cross-device sync without trusting a developer's cloud
- Prediction quality ranges from absent (Euki) to high-friction (Drip's BBT requirement)
- Android-only options leave iOS users with fewer privacy-first choices
- Shallow symptom logging in privacy-first apps (insufficient for PMDD, PCOS, endometriosis)
- UI quality significantly below mainstream apps

### Post-Roe legal context

Following the 2022 Dobbs decision, legal experts and security researchers flagged that period app data could be subpoenaed in abortion-related prosecutions. Key points:

- Most commercial apps are legally obligated to comply with court subpoenas due to their cloud architecture
- Data brokers can purchase and resell period data, creating exposure chains beyond the original app
- A 2025 BMC Women's Health study: ~73% of period apps still share sensitive health data with third parties
- No confirmed subpoena cases to date, though prosecutorial timelines are long

Local-only architecture is therefore a structural protection, not a preference — and the basis for treating the no-internet-permission constraint as non-negotiable.

## Technical notes (for PRD / architecture)

- **Build flavours**: A distinct F-Droid build flavour is required with all Google services removed (Firebase, Google Maps, Play Services, etc.). Notifications on F-Droid must use a non-FCM push mechanism (local scheduling only is sufficient for this app's notification model).
- **Encryption**: Local database should use SQLCipher or equivalent. Key management via device keychain / Android Keystore.
- **Biometric lock**: Flutter `local_auth` package or equivalent; fallback to PIN/password.
- **Predictions algorithm**: Standard moving-average cycle length calculation is sufficient for V1. No external model or API required.
