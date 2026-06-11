---
stepsCompleted: [1, 2, 3, 4]
inputDocuments:
  - "_bmad-output/planning-artifacts/prds/prd-Period Tracker-2026-06-10/prd.md"
  - "_bmad-output/planning-artifacts/architecture.md"
  - "_bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/DESIGN.md"
  - "_bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/EXPERIENCE.md"
---

# Period Tracker - Epic Breakdown

## Overview

This document provides the complete epic and story breakdown for Period Tracker, decomposing the requirements from the PRD, UX Design, and Architecture requirements into implementable stories.

## Requirements Inventory

### Functional Requirements

**F1 — Cycle Logging**
FR-001: User can log the start date of a cycle
FR-002: User can log the end date of a cycle
FR-003: User can log bleeding intensity per day (scale: spotting / light / medium / heavy)
FR-004: User can edit or delete any past cycle entry
FR-005: A partial cycle (start date logged, end date not yet known) is valid and displayed as in-progress

**F2 — Symptom Logging**
FR-006: User can log mood (options: happy / neutral / sad / anxious / irritable)
FR-007: User can log cramp intensity (none / mild / moderate / severe)
FR-008: User can log headache presence
FR-009: User can log acne presence
FR-010: User can log appetite change (increased / decreased / unchanged)
FR-011: User can add a free-form text note for physical or emotional observations
FR-013: Past symptom entries can be edited or deleted

**F3 — Predictions**
FR-014: App predicts the next cycle start date based on the user's average cycle length
FR-015: App displays a fertility window prediction centred around the estimated ovulation date
FR-016: App shows cycle length variation (shortest, longest, average) across all logged cycles
FR-017: At least one complete logged cycle is required before predictions are shown; the app communicates this clearly when data is insufficient
FR-018: Predictions update automatically whenever new cycle data is logged

**F4 — Visualisation**
FR-019: A calendar view shows past cycle days, current cycle phase, and predicted future cycle days
FR-020: Cycle phase (menstruation / follicular / ovulation window / luteal) is visually distinguished on the calendar
FR-021: Symptom entries are accessible per day from the calendar view
FR-022: A trend view shows cycle length per cycle over time (line or bar chart)
FR-023: A cycle is flagged as irregular when its length deviates by ≥7 days from the user's historical average
FR-043: A symptom phase overlay view shows how symptom occurrences (by type) distribute across cycle phases

**F5 — Notifications**
FR-024: User can create medication or supplement reminders with a name, recurrence, and configurable lead time (2h / 6h / 12h / 1 day / 3 days)
FR-025: User can enable cycle event alerts for: predicted cycle start, predicted cycle end, predicted ovulation window
FR-026: Lead time for cycle event alerts is configurable per alert: 2h / 6h / 12h / 1 day / 3 days before the event
FR-027: All notifications are scheduled locally on-device; no push notification service is used
FR-028: System notification permission is requested only when the user enables their first notification
FR-029: User can disable or delete any individual notification

**F6 — App Lock**
FR-030: User can enable app lock from settings (disabled by default)
FR-031: Supported authentication methods: PIN, alphanumeric password, biometric (Face ID / fingerprint)
FR-032: If biometric authentication fails or is unavailable, the app falls back to PIN or password
FR-033: App lock activates on launch and when the app returns from background after a user-configurable grace period (immediately / after 1 min / after 5 min)

**F7 — First Launch Experience**
FR-034: On first launch, the app displays a privacy explanation screen before the main interface
FR-035: The privacy screen summarises the app's data model: local-only storage, no internet permission, no account, encrypted data
FR-036: After acknowledging the privacy screen, the user proceeds directly to the main screen with no further setup
FR-037: No account creation, email address, or personal data is collected or requested at any point

**F8 — Info View**
FR-038: Privacy commitments card: plain-language statement of what data the app collects (none), how it is stored, and the no-internet-permission guarantee
FR-039: Developer manifesto card: explanation of why this project exists and the importance of privacy-first health tooling
FR-040: Bug reporting: opens the project issue tracker in the system browser via url_launcher
FR-041: Info view is accessible from the main navigation at all times

### NonFunctional Requirements

**NFR-1 — Privacy & Data Sovereignty**
NFR-001: The app declares no internet permission in its manifest; this is a hard architectural constraint, not a configurable option
NFR-002: All user data is stored locally on-device; no data is transmitted to any server, third party, or analytics service
NFR-003: The app includes no third-party analytics, advertising, or tracking SDKs
NFR-004: The open-source codebase enables independent community verification of NFR-001 through NFR-003

**NFR-2 — Health Disclaimer**
NFR-017: The app's Info view and first-launch screen state clearly that it is not a medical device and must not be relied upon as a method of contraception

**NFR-3 — Security**
NFR-005: Local data is encrypted at rest using SQLite3MultipleCiphers (AES-256)
NFR-006: Encryption keys are managed via the device keychain (iOS Keychain) or Android Keystore (AES-GCM + RSA OAEP, API 23+)
NFR-007: The app does not write sensitive data to system logs (avoid_print enforced)

**NFR-4 — Platform & Distribution**
NFR-008: The app ships on iOS App Store, Google Play Store, and F-Droid at V1 launch
NFR-009: A distinct F-Droid build variant is maintained; it contains no Google services (no Firebase, FCM, Play Services)
NFR-010: Notifications in the F-Droid build use local scheduling only, with no FCM dependency
NFR-011: The app supports ≥90% of active Android and iOS versions at time of release
NFR-012: Feature parity is maintained across all three distribution channels

**NFR-5 — Localisation**
NFR-013: The app ships in English and French at V1 launch
NFR-014: Language defaults to device locale; a manual override is available in settings

**NFR-6 — Accessibility**
NFR-015: The app conforms to WCAG 2.1 Level AA — colour contrast (≥4.5:1 normal text, ≥3:1 large text), touch targets (≥44×44pt iOS / ≥48×48dp Android), VoiceOver and TalkBack navigation, text resizability up to 200%
NFR-016: All interactive elements have accessible labels

**NFR-7 — UX Quality**
NFR-020: The app's visual design and interaction quality must be competitive with mainstream period tracking apps (Flo, Clue)
NFR-021: Navigation, layout, and typography follow platform conventions (Apple HIG on iOS, Material Design 3 on Android)

**NFR-8 — Monetisation**
NFR-018: The app is and remains free, with no advertising, no premium tier, and no subscription; this is a hard constraint
NFR-019: The app requests no payment information and integrates no payment SDK

### Additional Requirements

- **Project already initialized**: Project was created with `flutter create`; first work is Feature-First folder structure setup, all dependencies in pubspec.yaml, analysis_options.yaml, l10n.yaml, and build.yaml configuration.
- **Mandatory startup sequence**: `EncryptionService.init()` → `flutter_secure_storage.read('db_key')` → if null: generate AES key → write to secure storage → `AppDatabase.open(encryptionKey)` → ProviderScope. Must complete before any app content renders.
- **Two-level startup gate**: `startupStateProvider` checks `hasSeenPrivacyScreen` first (→ onboarding), then `appLockNotifierProvider` (→ locked), then renders main content. Onboarding check runs before App Lock check.
- **F-Droid build flavor**: `productFlavors` in `android/app/build.gradle` (standard + fdroid) + `dart-define=FDROID_BUILD=true`; `const bool isFdroid = bool.fromEnvironment('FDROID_BUILD');` used at runtime to suppress any Google Services calls.
- **Drift schema migrations**: Export schema JSON before every schema change, bump `schemaVersion`, define `MigrationStrategy` in `beforeOpen`.
- **Background resume lock**: `AppLifecycleListener` triggers re-lock check; grace period from settings determines re-authentication requirement.
- **CI/CD**: GitHub Actions pipeline: `analyze → test → build APK → build iOS (no-codesign)`. Fastlane for Play Store, App Store, and F-Droid releases. `.g.dart` files committed to git (CI does not run build_runner).
- **predictions/ has no data/ layer**: `ComputePredictionsUseCase` receives `List<Cycle>` directly from `PredictionsNotifier`; no DAO or Repository for predictions.
- **Local notification scheduling**: `flutter_local_notifications` with `UNUserNotificationCenter` (iOS) and `AlarmManager` / exact alarms (Android).
- **app_lock 5-attempt lockout**: 5 failed PIN/password attempts → 30-second lockout with countdown timer. No "Forgot PIN" option in V1.

### UX Design Requirements

UX-DR1: Implement complete design token system in `core/theme/` — full color palette (primary/secondary/phase colors/neutrals/semantic/dark mode surfaces), Nunito typography scale (13 roles from Display to Label Small), spacing system (7 tokens), shape scale (6 radii from xs=4dp to pill=9999dp). All as typed Dart constants.
UX-DR2: Implement CalendarCell component with 8 visual states (default, today, confirmed phase, predicted phase, has-bleeding-log, has-symptoms, irregular-flag, selected); phase tint fills; bleeding intensity dot (4 sizes: 4/6/8/10dp); secondary dot for symptoms; today ring (2dp primary); dashed 1.5dp prediction border at 60% phase opacity; semantic accessibility label per EXPERIENCE.md spec.
UX-DR3: Implement DayDetailSheet bottom sheet — drag handle, date header + PhaseChip, Cycle section (period start/end toggles, bleeding intensity chips visible after start is set), Symptoms section (SymptomTile 3-column grid, inline mood sub-row, inline cramps sub-row, note TextField), Save/Update full-width button, unsaved-changes confirmation alert, pre-populated mode for existing data.
UX-DR4: Implement LogFAB — extended pill with "Log today" label, collapses to circular icon-only when not on current month, single first-open scale pulse animation (1.0→1.08→1.0, 600ms, once only, never repeated).
UX-DR5: Implement PredictionCard with 5 content variants (hidden/no data, in-progress cycle, 1-cycle with notice, ≥2-cycle full, overdue language with no alarming framing), 3dp top accent bar, tappable scroll-to-prediction with cell highlight animation, `Semantics(liveRegion: true)` wrapper.
UX-DR6: Implement Trends screen with two sub-views (swipeable): Cycle Length line chart (fl_chart, irregular dot + text annotation, average dashed reference line, tooltip on data point tap) and Symptom Overlay bar chart (fl_chart, 4 phase groups, symptom filter chips, tooltip on bar tap). Full VoiceOver/TalkBack navigability with spoken values.
UX-DR7: Implement SymptomTile — 3-column square-aspect grid, selected/unselected visual states, inline mood selector (5 options), inline cramp intensity selector (4 options), note tile → free-form TextField, `HapticFeedback.lightImpact()` on toggle.
UX-DR8: Implement NotificationRow — toggle, animated lead-time chip selector (AnimatedSize expand/collapse, 200ms), permission-denied inline prompt with "Check settings" link opening app system settings page.
UX-DR9: Implement AppLockScreen — biometric auto-trigger on screen display, PIN pad (3-column number grid, 60dp cells, rounded.md), password field with show/hide toggle, 5-attempt lockout with visible 30s countdown, fade transition on successful unlock.
UX-DR10: Implement PrivacyScreen — 4 content blocks (local storage / no internet / no account / encrypted) with icons, medical disclaimer in body_small, single "Continue" CTA (no back/skip), `hasSeenPrivacyScreen` flag set on Continue tap, re-shown on next launch if killed before Continue.
UX-DR11: Implement calendar month navigation — left/right swipe with 250ms ease-in-out horizontal slide, chevron `<`/`>` buttons, unbounded past/future navigation, "Today" button/chip in header when not viewing current month.
UX-DR12: Implement all 8 state patterns from EXPERIENCE.md: empty (no cycles), first cycle in progress, first cycle complete (1 cycle), sufficient data (≥2 cycles), irregular cycle flagged, app locked, notification permission denied, theme (light/dark/system from Settings).
UX-DR13: Implement accessibility floor — all touch targets ≥44×44pt/48×48dp (use GestureDetector hit-test extension for small calendar cells), semantic labels on every interactive and informational element per EXPERIENCE.md specs, calendar grid row/column headers, text scaling to 200% with flexible height containers, `Semantics(container: true)` on PredictionCard, live region on dynamic updates.
UX-DR14: Implement platform behavioral deltas — CupertinoTabBar appearance on iOS vs Material3 NavigationBar on Android (NavigationBar widget with Material3 styling), platform-specific biometric (Face ID / fingerprint), safe area insets via SafeArea.
UX-DR15: Implement reduced-motion support — check `MediaQuery.of(context).disableAnimations`; when true, all slide/scale animations replaced by 150ms opacity fades; state changes remain instant and legible without motion.
UX-DR16: Implement full animation set per EXPERIENCE.md — month change slide (250ms), sheet open/close (300ms/200ms), calendar cell phase fade (200ms), PredictionCard appearance (300ms fade+slide), SymptomTile cross-fade (150ms), FAB pulse (600ms once), lead-time AnimatedSize (200ms).
UX-DR17: Implement dark mode — Material 3 tonal elevation using 4 dark surface tokens (`dark_background`, `dark_surface`, `dark_surface_elevated`, `dark_surface_highest`); phase color tints replaced by phase color at 15% opacity on `dark_surface`; primary lightens to `primary_light` for text/icon roles in dark mode.
UX-DR18: Implement empty state components — calendar empty prompt card ("Log your first period to get started."), Trends empty state (illustration + "Complete at least 2 cycles to see your trend."), Symptom Overlay empty state per symptom type ("[Symptom] not yet logged. Start logging symptoms to see patterns.").
UX-DR19: Implement localized copy following voice/tone guidelines — hedged prediction language ("Period expected around…"), non-alarming irregular flag text ("This cycle was longer than your usual range"), correct copy for 6 documented contexts (empty calendar, prediction, irregular, in-progress, insufficient data, notification denied).
UX-DR20: Implement Settings screen — theme selector (Light/Dark/System, immediate effect), language override (EN/FR, defaults to device locale), grace period selector (Immediately/1 min/5 min), App Lock toggle (routes to App Lock Setup Flow), Notifications row (routes to Notification Settings screen).

### FR Coverage Map

FR-001: Epic 2 — Log cycle start date
FR-002: Epic 2 — Log cycle end date
FR-003: Epic 2 — Log bleeding intensity per day
FR-004: Epic 2 — Edit/delete past cycle entry
FR-005: Epic 2 — Partial cycle (in-progress) display
FR-006: Epic 2 — Log mood
FR-007: Epic 2 — Log cramp intensity
FR-008: Epic 2 — Log headache presence
FR-009: Epic 2 — Log acne presence
FR-010: Epic 2 — Log appetite change
FR-011: Epic 2 — Free-form text note
FR-013: Epic 2 — Edit/delete past symptom entries
FR-014: Epic 3 — Predict next cycle start date
FR-015: Epic 3 — Fertility window prediction
FR-016: Epic 3 — Cycle length variation (min/max/avg)
FR-017: Epic 3 — Min 1 complete cycle before predictions shown
FR-018: Epic 3 — Predictions update on new cycle data
FR-019: Epic 2 — Calendar view (past + current + predicted)
FR-020: Epic 2 — Phase visually distinguished on calendar
FR-021: Epic 2 — Symptoms accessible per day from calendar
FR-022: Epic 3 — Trend view — cycle length chart
FR-023: Epic 3 — Irregular cycle flag (≥7 day deviation)
FR-024: Epic 4 — Medication/supplement reminders
FR-025: Epic 4 — Cycle event alerts (start/end/ovulation)
FR-026: Epic 4 — Configurable lead time per alert
FR-027: Epic 4 — Local-only notification scheduling
FR-028: Epic 4 — System permission on first notification only
FR-029: Epic 4 — Disable/delete any notification
FR-030: Epic 5 — Enable app lock from settings
FR-031: Epic 5 — PIN / password / biometric auth methods
FR-032: Epic 5 — Biometric fallback to PIN/password
FR-033: Epic 5 — App lock on launch + background-resume + grace period
FR-034: Epic 1 — Privacy screen on first launch
FR-035: Epic 1 — Privacy screen content (local/no-internet/no-account/encrypted)
FR-036: Epic 1 — Proceed to main screen after acknowledgement
FR-037: Epic 1 — No account or personal data collected
FR-038: Epic 5 — Privacy commitments card (Info view)
FR-039: Epic 5 — Developer manifesto card
FR-040: Epic 5 — Bug reporting via url_launcher
FR-041: Epic 5 — Info view accessible from main nav
FR-043: Epic 3 — Symptom phase overlay view

## Epic List

### Epic 1: App Foundation, Privacy & Navigation Shell

Users can install the app, experience a trustworthy privacy-first onboarding (privacy screen), and navigate the main shell (4 tabs). The complete technical foundation is in place: design tokens, encrypted database, EN/FR localisation, F-Droid build flavor, and CI pipeline.

**FRs covered:** FR-034, FR-035, FR-036, FR-037
**Also covered:** Project setup (pubspec.yaml, analysis_options.yaml, l10n.yaml, build.yaml), core/theme (design tokens), core/database + EncryptionService, core/l10n (EN + FR .arb), navigation shell (IndexedStack + BottomNavigationBar), two-level startup gate (onboarding → app lock → main), F-Droid productFlavors + dart-define, CI GitHub Actions pipeline

### Epic 2: Cycle & Symptom Logging with Calendar

Users can log period dates with bleeding intensity, record symptoms (mood, cramps, headache, acne, appetite, free-form notes) for any day, and view their complete health history on an interactive calendar with phase colours. The DayDetailSheet is fully built in this epic.

**FRs covered:** FR-001, FR-002, FR-003, FR-004, FR-005, FR-006, FR-007, FR-008, FR-009, FR-010, FR-011, FR-013, FR-019, FR-020, FR-021

### Epic 3: Predictions & Trend Visualisation

Users understand their cycle patterns — predicted next period, fertility window, cycle length variation (min/max/avg), irregular cycle detection and flagging, cycle length trend chart, and symptom phase overlay view.

**FRs covered:** FR-014, FR-015, FR-016, FR-017, FR-018, FR-022, FR-023, FR-043

### Epic 4: Local Notifications & Reminders

Users receive timely, privacy-safe local-only reminders for cycle events and medication/supplements. No server, no FCM. System permission is requested only on first notification enable. F-Droid build has identical functionality.

**FRs covered:** FR-024, FR-025, FR-026, FR-027, FR-028, FR-029

### Epic 5: App Security, Settings & Information

Users can protect their health data with app lock (PIN / biometric / password + configurable grace period), customise the app experience (theme, language, grace period), and access privacy commitments, the developer manifesto, and bug reporting.

**FRs covered:** FR-030, FR-031, FR-032, FR-033, FR-038, FR-039, FR-040, FR-041

---

## Epic 1: App Foundation, Privacy & Navigation Shell

Users can install the app, experience a trustworthy privacy-first onboarding, and navigate the main shell (4 tabs). The complete technical foundation is in place: design tokens, encrypted database, EN/FR localisation, F-Droid build flavor, and CI pipeline.

### Story 1.1: Project Setup & Build Configuration

As a developer,
I want all project dependencies, linting rules, localisation tooling, F-Droid build flavor, and CI pipeline configured,
So that every subsequent story builds on a reproducible, correctly-constrained foundation with F-Droid parity enforced from day one.

**Acceptance Criteria:**

**Given** the project was initialized with `flutter create`,
**When** configuration is complete,
**Then** `pubspec.yaml` declares all required dependencies (drift 2.33.0+, sqlite3 v3.x, flutter_riverpod 3.0, riverpod_annotation, riverpod_generator, build_runner, drift_dev, flutter_secure_storage, local_auth ^2.x, flutter_local_notifications, fl_chart, url_launcher ^6.x, flutter_lints, riverpod_lint, custom_lint) with no network-capable third-party SDKs.
**And** `analysis_options.yaml` includes `flutter_lints`, `riverpod_lint`, and enforces `avoid_print`.
**And** `l10n.yaml` is configured for Flutter gen-l10n with output in `lib/core/l10n/`.
**And** `build.yaml` is configured for build_runner with Riverpod + Drift codegen.
**And** `android/app/build.gradle` declares two `productFlavors`: `standard` and `fdroid`.
**And** `const bool isFdroid = bool.fromEnvironment('FDROID_BUILD');` compiles correctly in both flavors.
**And** `lib/core/l10n/app_en.arb` and `app_fr.arb` exist with the app name and a placeholder string defined.
**And** `.github/workflows/ci.yml` runs sequentially: `flutter analyze` → `flutter test` → `flutter build apk` → `flutter build ios --no-codesign`.
**And** `flutter analyze` passes with zero errors or warnings.

### Story 1.2: Encrypted Database Foundation

As a user,
I want my health data to be encrypted on-device from the first time I open the app,
So that my cycle and symptom data remains protected even if my device is physically compromised.

**Acceptance Criteria:**

**Given** `core/security/encryption_service.dart` and `core/database/app_database.dart` are implemented,
**When** the app starts for the first time,
**Then** `EncryptionService.init()` reads `flutter_secure_storage` for key `'db_key'`; finding null, it generates a cryptographically random AES-256 key, writes it to secure storage, and returns it.
**And** on subsequent launches, the existing key is read from secure storage without regeneration.
**And** `AppDatabase` (Drift) opens only after receiving the key from `EncryptionService`, using SQLite3MultipleCiphers (NOT `sqlcipher_flutter_libs`).
**And** `core/errors/app_exception.dart` defines a sealed class `AppException` with at least `DatabaseException` and `ValidationException` subtypes.
**And** `main.dart` calls `EncryptionService.init()` before `runApp()`, passes the key to `AppDatabase.open()`, then wraps the app in `ProviderScope`.
**And** `core/utils/haptics.dart` defines `HapticFeedback` wrappers: `lightImpact()`, `mediumImpact()`, `successPattern()`.
**And** `core/utils/date_formatter.dart` provides a `formatDate(DateTime, BuildContext)` helper (presentation layer only).
**And** a test `test/core/database/app_database_test.dart` using `NativeDatabase.memory()` verifies the schema opens and the `cycles` + `symptoms` tables exist.

### Story 1.3: Core Design System

As a user,
I want the app to have a polished, consistent visual identity from the very first screen,
So that Period Tracker feels trustworthy and high-quality immediately.

**Acceptance Criteria:**

**Given** `core/theme/` is fully implemented,
**When** the app renders in light mode,
**Then** `app_colors.dart` defines all color tokens from DESIGN.md: primary (#800080), primary_light (#CC80CC), primary_surface_tint (#F5EAF5), primary_dark (#5C005C), secondary (#E8729A), secondary_light, secondary_surface, 4 phase colors + 4 phase tints, 6 neutrals (900→50), semantic colors (error #C62828, warning, success, irregular_flag #FF5722), and 4 dark mode surface tokens (dark_background #0F0A14, dark_surface, dark_surface_elevated, dark_surface_highest).
**And** `app_text_styles.dart` defines the full Nunito type scale (13 roles: Display Large → Label Small) with correct size/weight/line-height/letter-spacing per DESIGN.md.
**And** `app_theme.dart` produces a `ThemeData` for light mode and dark mode using Material 3, with Nunito font, the custom color scheme, and shape themes matching the scale (xs=4, sm=8, md=12, lg=16, xl=24, pill=9999).
**And** spacing constants (7 tokens) are defined as typed constants accessible across the project.
**And** in dark mode, background = `dark_background`, cards = `dark_surface`, primary text/icon = `primary_light`; phase tints are replaced by phase color at 15% opacity on `dark_surface`.
**And** `app.dart`'s `MaterialApp` references both `ThemeData` (light + dark) and respects `MediaQuery.platformBrightness` when system theme is active.
**And** `flutter analyze` passes with zero errors after these additions.

### Story 1.4: Navigation Shell & Startup Gate

As a user,
I want the app to route me instantly and correctly to the privacy screen, lock screen, or main navigation on launch,
So that I never see the wrong screen and my data access is gated appropriately.

**Acceptance Criteria:**

**Given** `app.dart` and `navigation/main_navigation.dart` are implemented with Riverpod,
**When** the app starts,
**Then** `startupStateProvider` (a `@riverpod` provider) checks `settingsNotifierProvider.valueOrNull?.hasSeenPrivacyScreen ?? false`; if false → returns `StartupState.onboarding`.
**And** if `hasSeenPrivacyScreen` is true, checks `appLockNotifierProvider.valueOrNull ?? false`; if true → returns `StartupState.locked`.
**And** if both pass → returns `StartupState.ready`.
**And** `app.dart` renders a `Consumer` in `MaterialApp.home` that switches on `StartupState`: `.onboarding` → `PrivacyScreen`, `.locked` → `AppLockScreen` (empty placeholder `Scaffold`), `.ready` → `MainNavigation`.
**And** `MainNavigation` renders an `IndexedStack` with 4 tabs (Calendar, Trends, Info, Settings — all empty placeholder `Scaffold` bodies in this story).
**And** the bottom navigation bar uses `NavigationBar` (Material 3) on Android and `CupertinoTabBar` visual appearance on iOS, with icons: `calendar_month`, `show_chart`, `info_outline`, `settings`.
**And** the Calendar tab (index 0) is the default active tab.
**And** `SafeArea` handles Dynamic Island / notch / system gesture insets on both platforms.
**And** `settingsNotifierProvider` uses `shared_preferences` to persist `hasSeenPrivacyScreen` (and future non-sensitive settings); no health data is stored in `shared_preferences`.

### Story 1.5: First Launch Privacy Screen

As a user opening the app for the first time,
I want to see a clear, honest explanation of how the app handles my data before I access any content,
So that I can make an informed decision to trust Period Tracker with my health information.

**Acceptance Criteria:**

**Given** `hasSeenPrivacyScreen` is false (first install),
**When** the app launches,
**Then** `PrivacyScreen` takes the full screen with no tab bar, no back button, and no navigation chrome.
**And** the screen displays: app icon (80dp) + app name in `headline_large` `primary` at top; background `primary_surface_tint`.
**And** 4 content blocks with leading icons and `body_large` localized text appear in order: (1) `lock_outline` — local-only storage, (2) `wifi_off` — no internet permission, (3) `person_off` — no account required, (4) `enhanced_encryption` — encrypted on-device.
**And** a medical disclaimer in `body_small` `neutral_500` reads: "Period Tracker is not a medical device and must not be relied upon as a method of contraception." (localized).
**And** a single full-width "Continue" button (`colors.primary`, `rounded.md`, 52dp height, fixed bottom, 20dp horizontal margin) is the only available action.
**And** tapping "Continue" persists `hasSeenPrivacyScreen = true` via `settingsNotifierProvider`, which triggers `startupStateProvider` to re-evaluate and navigate to `MainNavigation`.
**And** if the app is killed before "Continue" is tapped, `PrivacyScreen` appears again on next launch.
**And** all user-visible text is available in both English (`app_en.arb`) and French (`app_fr.arb`).
**And** the "Continue" button has `Semantics(label: 'Continue')` and a minimum touch target of 52dp height × full width.
**And** the screen content is scrollable to support text scaling up to 200% without the "Continue" button obscuring content.

---

## Epic 2: Cycle & Symptom Logging with Calendar

Users can log period dates with bleeding intensity, record symptoms for any day, and view their complete health history on an interactive calendar with phase colours.

### Story 2.1: Log Period Start — Cycle Stack & Calendar Foundation

As a user,
I want to log the start of my period and immediately see it reflected on the calendar,
So that I have a visual record of my cycle from day one.

**Acceptance Criteria:**

**Given** the complete `feature/cycle` stack is implemented (entities, use cases, DAO, mapper, notifier),
**When** I tap the LogFAB or any calendar cell,
**Then** the DayDetailSheet slides up (300ms ease-out) with a drag handle, date header in `title_large`, and a "Cycle" section with a "Period start" toggle button.
**And** tapping "Period start" fills the button with `colors.primary` (selected state).
**And** tapping "Save" (full-width, `colors.primary`, `rounded.md`, 52dp) persists the cycle start date via `SaveCycleUseCase` → `ICycleRepository` → `CycleDAO`.
**And** `HapticFeedback.mediumImpact()` fires on successful save; the sheet animates down (200ms ease-in); the CalendarCell updates instantly to `phase_menstruation_tint` background (no loading spinner).
**And** a partial cycle (`Cycle` with null `endDate`) is valid; the calendar shows `phase_menstruation_tint` from start date to today.
**And** `CycleNotifier` is a `@riverpod StreamNotifier<List<Cycle>>` backed by `ICycleRepository.watchCycles()` Drift stream.
**And** `Cycle` entity: `{ id, startDate: DateTime, endDate: DateTime? }`. `CyclePhase` enum: menstruation/follicular/ovulation/luteal. `BleedingIntensity` enum: spotting/light/medium/heavy.
**And** Drift `cycles` table: `id INTEGER PK AUTOINCREMENT`, `start_date INTEGER NOT NULL` (Unix ms), `end_date INTEGER` (nullable), `bleeding_intensity TEXT` (nullable, enum name), `created_at INTEGER NOT NULL`, `updated_at INTEGER NOT NULL`.
**And** the LogFAB (bottom-right, 16dp above nav bar, pill shape, `colors.primary`, "Log today" label) plays a single scale pulse (1.0→1.08→1.0, 600ms) on first-ever post-privacy-screen app open, never repeated.
**And** a prompt card above the calendar grid reads "Log your first period to get started." when zero cycles exist; it disappears after the first log.
**And** dragging the DayDetailSheet below 40% height or fast flick dismisses without saving.
**And** all strings added to `app_en.arb` and `app_fr.arb`.
**And** `test/features/cycle/domain/use_cases/save_cycle_use_case_test.dart` verifies the use case with a mocked `ICycleRepository` (mocktail).

### Story 2.2: Log Period End & Bleeding Intensity

As a user,
I want to log when my period ends and record the bleeding intensity for each day,
So that I have a complete cycle record that enables accurate predictions.

**Acceptance Criteria:**

**Given** a period start has been logged,
**When** I open the DayDetailSheet for any date,
**Then** a "Period end" toggle appears below "Period start" in the Cycle section.
**And** the "Period end" toggle is disabled and annotated until a period start is set for this cycle.
**And** after tapping "Period start", a bleeding intensity row of 4 pill chips appears: Spotting / Light / Medium / Heavy (only one selectable at a time, filled `colors.primary` when selected).
**And** tapping "Save" with an end date set persists `endDate` on the `Cycle` entity via `UpdateCycleUseCase`.
**And** if end date is before start date, an inline validation message appears: "End date must be on or after start date." and save is blocked.
**And** `HapticFeedback.successPattern()` fires the first time a complete cycle (with end date) is saved.
**And** a partial cycle (start only, no end) remains valid; the calendar continues to show the menstruation tint to today.
**And** all new strings added to both `app_en.arb` and `app_fr.arb`.

### Story 2.3: Edit & Delete Cycle Entries

As a user,
I want to edit or delete any past cycle entry,
So that I can correct mistakes without losing my entire cycle history.

**Acceptance Criteria:**

**Given** a CalendarCell has cycle data,
**When** I long-press (≥400ms) that cell,
**Then** a contextual menu appears with "Edit entry" and "Delete entry" options.
**And** "Edit entry" opens the DayDetailSheet pre-populated with existing cycle data; "Save" is replaced by "Update."
**And** tapping "Update" calls `UpdateCycleUseCase`; the CalendarCell updates immediately.
**And** "Delete entry" shows a confirmation dialog: "Delete entry for [date]?" with "Delete" (destructive, `colors.error`) and "Cancel."
**And** `HapticFeedback.mediumImpact()` fires on the destructive delete confirmation.
**And** confirming delete calls `DeleteCycleUseCase`; the cycle is removed from DB and the calendar reverts to neutral state instantly.
**And** long-press on an empty cell opens the DayDetailSheet in add mode.
**And** the DayDetailSheet shows "Discard changes?" (with "Discard" / "Keep editing") if dismissed with unsaved modifications.
**And** all strings added to both `app_en.arb` and `app_fr.arb`.

### Story 2.4: Calendar Phase Visualization & Month Navigation

As a user,
I want to see my cycle phases displayed clearly on the calendar and navigate through months effortlessly,
So that I can understand my complete cycle history at a glance.

**Acceptance Criteria:**

**Given** cycles are logged,
**When** the CalendarScreen renders,
**Then** CalendarCell implements all 8 visual states: default (neutral), today (`primary_surface_tint` bg + `primary` 2dp ring), confirmed phase (phase tint fill), predicted phase (30% phase color overlay + 1.5dp dashed border at 60% phase opacity), has-bleeding-log (intensity dot bottom-center: 4/6/8/10dp for spotting/light/medium/heavy), has-symptoms (`secondary` 4dp dot bottom-right), irregular-cycle (`irregular_flag` 1.5dp ring), selected (`primary` 2dp solid border).
**And** phase tints: menstruation=#FDEDF2, follicular=#EEF0FB, ovulation=#FFF0EB, luteal=#F8EBF9 (light mode); in dark mode, phase color at 15% opacity on `dark_surface`.
**And** month navigation: left/right swipe (250ms ease-in-out horizontal slide) + `<` / `>` chevron buttons; unbounded past/future navigation.
**And** a "Today" chip appears in the month header when not viewing the current month; tapping it returns to today.
**And** phase legend PhaseChips appear below the month header.
**And** all animations respect `MediaQuery.of(context).disableAnimations` — when true, 150ms opacity fade replaces all slide/scale transitions.
**And** each CalendarCell semantic label: `"[Day of week], [Month Day] — [Phase if known], [bleeding detail if any], [symptom count if any]"`.
**And** calendar grid row headers announce "Week of [Month Day]"; column headers announce day abbreviations.
**And** all CalendarCell touch targets ≥44×44dp (use `GestureDetector` with extended hit-test size where needed).

### Story 2.5: Symptom Logging

As a user,
I want to log my mood, physical symptoms, and personal notes for any day,
So that I can track how I feel throughout my cycle and identify patterns over time.

**Acceptance Criteria:**

**Given** the complete `feature/symptoms` stack is implemented (entities, use cases, DAO, mapper, notifier),
**When** I open the DayDetailSheet for any date,
**Then** a "Symptoms" section appears below the Cycle section, with a 3-column SymptomTile grid: Mood / Cramps / Headache / Acne / Appetite / Note.
**And** tapping Mood reveals an inline chip row: Happy / Neutral / Sad / Anxious / Irritable; selected mood shows as a sub-label below the tile.
**And** tapping Cramps reveals an inline chip row: None / Mild / Moderate / Severe.
**And** Headache and Acne are simple boolean toggles.
**And** tapping Appetite reveals: Increased / Decreased / Unchanged.
**And** tapping Note reveals a multiline `TextField` (3-line initial, expands with content) at the bottom of the Symptoms section.
**And** `HapticFeedback.lightImpact()` fires on each SymptomTile toggle.
**And** selected SymptomTile: `primary_surface_tint` bg, `primary` icon + label, 2dp `primary` border. Unselected: `neutral_100` bg, `neutral_500` icon, `neutral_700` label.
**And** "Save" persists all symptom entries via `SaveSymptomUseCase` → `ISymptomRepository` → `SymptomDAO`.
**And** a day with any symptoms logged causes the `secondary` 4dp dot to appear on its CalendarCell.
**And** Drift `symptoms` table: `id INTEGER PK AUTOINCREMENT`, `date INTEGER NOT NULL`, `type TEXT NOT NULL` (SymptomType enum name), `raw_value TEXT` (enum name or `"true"` for booleans), `note TEXT` (nullable), `created_at INTEGER NOT NULL`.
**And** each SymptomTile semantic label: `"[Symptom name] — [selected/not selected]"`.
**And** all strings added to both `app_en.arb` and `app_fr.arb`.
**And** `test/features/symptoms/domain/use_cases/save_symptom_use_case_test.dart` verifies the use case with a mocked `ISymptomRepository`.

### Story 2.6: Edit & Delete Symptom Entries

As a user,
I want to edit or clear any past symptom entry,
So that I can correct inaccurate logs without losing the rest of my symptom history.

**Acceptance Criteria:**

**Given** a date has symptom data logged,
**When** I open the DayDetailSheet for that date,
**Then** the sheet opens pre-populated with existing symptom values (selected tiles, mood/cramp values, note content).
**And** modifying any value and tapping "Update" calls `SaveSymptomUseCase` (upsert) and the changes reflect immediately.
**And** de-selecting a symptom tile and saving clears that symptom entry for the day.
**And** de-selecting all symptoms for a date and saving removes the `secondary` dot from that CalendarCell.
**And** the unsaved-changes confirmation alert ("Discard changes?") appears if the user attempts to dismiss with modified but unsaved symptom data.
**And** each symptom type can be cleared independently without affecting other types for the same date.

---

## Epic 3: Predictions & Trend Visualisation

Users understand their cycle patterns — predicted next period, fertility window, cycle length variation, irregular cycle detection, trend charts, and symptom phase overlay.

### Story 3.1: Cycle Predictions Engine & PredictionCard

As a user,
I want to see my next predicted period, fertility window, and cycle statistics as soon as I've logged one complete cycle,
So that I can plan ahead with data-backed estimates derived entirely from my own history.

**Acceptance Criteria:**

**Given** `feature/predictions` is implemented (no `data/` layer — `ComputePredictionsUseCase` is pure Dart),
**When** I have at least one complete cycle logged,
**Then** `ComputePredictionsUseCase.execute(List<Cycle>)` returns `CyclePrediction { nextStartDate, fertilityWindow: FertilityWindow { start, end }, avgLength, minLength, maxLength }`.
**And** algorithm: `avgLength` = mean of all complete cycle lengths (length = `endDate` − `startDate` + 1 days). `nextStartDate` = last cycle `startDate` + `avgLength`. Ovulation day = last cycle `startDate` + `avgLength` − 14. Fertility window = ovulation day − 4 → ovulation day (5-day range).
**And** `PredictionsNotifier` is a `@riverpod Notifier<CyclePrediction?>` watching `cycleNotifierProvider` reactively; no DAO, no repository.
**And** `PredictionCard` shows one of 5 variants: **Hidden** (zero cycles); **In-progress** (start only): "Cycle in progress — Day [N]" + Menstruation PhaseChip; **1 complete cycle**: "Period expected around [date range ±2 days]" + "Based on 1 cycle — predictions improve with more data"; **≥2 complete cycles**: "Period expected around [date range]" + "Based on [N] cycles · avg [X] days"; **Overdue** (predicted start passed, no new cycle): "Period was expected around [date range]" — no alarming language.
**And** PredictionCard: 3dp `primary` top accent bar, `rounded.lg`, `primary_surface_tint` bg (light) / `dark_surface` (dark), elevation 1dp.
**And** tapping the card scrolls the CalendarScreen to the predicted date range (200ms cell highlight fade).
**And** `Semantics(container: true, liveRegion: true)` wraps PredictionCard.
**And** predicted phase days (follicular, ovulation, luteal) render as predicted-phase CalendarCell state once the current cycle's end date is logged.
**And** predictions recompute automatically whenever `cycleNotifierProvider` emits (FR-018).
**And** `test/features/predictions/domain/use_cases/compute_predictions_use_case_test.dart` tests the algorithm with plain `List<Cycle>` — no mocks needed.
**And** all strings in `app_en.arb` and `app_fr.arb` using hedged language ("expected around", "Based on [N] cycles").

### Story 3.2: Cycle Length Trend Chart & Irregular Detection

As a user,
I want to see how my cycle length evolves over time and be informed — without alarm — when a cycle falls outside my usual range,
So that I can notice long-term patterns in my cycle.

**Acceptance Criteria:**

**Given** at least 2 complete cycles are logged,
**When** I tap the Trends tab,
**Then** the TrendsScreen shows a top tab indicator (2 tabs: "Cycle Length" / "Symptom Overlay") with left/right swipe to switch sub-views.
**And** the Cycle Length sub-view renders a `fl_chart` line chart: X-axis = "Cycle [N]" (month abbreviation when >8 cycles), Y-axis = days (auto-scaled, min 14 / max 45).
**And** line: 2dp `primary`; markers: 8dp filled `primary` circles.
**And** dashed horizontal average reference line at `avgLength`, labeled "Avg [X] days" in `neutral_300`.
**And** a cycle is irregular when its length deviates ≥7 days from `avgLength` (FR-023); irregular points: 12dp `irregular_flag` circles with text annotation "[N] days — longer/shorter than your usual range."
**And** tapping a data point shows tooltip: "Cycle [N] — [start date] to [end date] — [X] days" (+ irregular note if applicable).
**And** `TrendsNotifier` derives from `cycleNotifierProvider`; no direct DB access.
**And** empty state (< 2 cycles): "Complete at least 2 cycles to see your trend."
**And** data points navigable via VoiceOver/TalkBack with spoken values: "Cycle 3, 42 days, longer than your usual range."
**And** irregular cycle flag also triggers the `irregular_flag` ring on affected CalendarCell days.
**And** all strings in `app_en.arb` and `app_fr.arb`.

### Story 3.3: Symptom Phase Overlay Chart

As a user,
I want to see how my symptoms distribute across cycle phases,
So that I can identify whether my mood or physical symptoms correlate with a specific phase.

**Acceptance Criteria:**

**Given** at least one symptom is logged across at least one complete cycle,
**When** I navigate to the Symptom Overlay sub-view,
**Then** a `fl_chart` bar chart renders with 4 X-axis groups: Menstruation / Follicular / Ovulation window / Luteal.
**And** each bar height = total symptom occurrences for that phase across all logged cycles (cumulative count).
**And** each bar uses its phase color: `phase_menstruation`, `phase_follicular`, `phase_ovulation`, `phase_luteal`.
**And** a horizontal scrollable chip row above the chart allows single-select filter: Mood / Cramps / Headache / Acne / Appetite (default: Mood); chart re-renders on selection.
**And** tapping a bar shows tooltip: "[Phase] phase — [N] occurrences of [Symptom]."
**And** empty state per symptom type: "[Symptom] not yet logged. Start logging symptoms to see patterns."
**And** chart bars navigable via VoiceOver/TalkBack: "[Phase] phase — [N] occurrences of [symptom]."
**And** symptom-phase aggregation computed from `cycleNotifierProvider` + `symptomNotifierProvider`; no DAO access.
**And** all strings in `app_en.arb` and `app_fr.arb`.

---

## Epic 4: Local Notifications & Reminders

Users receive timely, privacy-safe local-only reminders for cycle events and medication/supplements. No server, no FCM. System permission requested only on first notification enable.

### Story 4.1: Cycle Event Alerts

As a user,
I want to enable local-only reminders for my predicted period, ovulation window, and cycle end — without giving the app any network access,
So that I get timely nudges without compromising my privacy.

**Acceptance Criteria:**

**Given** `feature/notifications` is implemented (`NotificationService`, `ScheduleNotificationsUseCase`, `CancelNotificationUseCase`, `NotificationNotifier`, `NotificationSettingsScreen`),
**When** I navigate to Settings → Notifications,
**Then** `NotificationSettingsScreen` shows 3 predefined `NotificationRow` entries: "Predicted cycle start" / "Predicted ovulation window" / "Predicted cycle end."
**And** each row has a Material 3 `Switch` (track color `colors.primary` when active).
**And** toggling any switch on for the first time globally triggers the system notification permission request (FR-028); if granted, the toggle activates; if denied, the toggle returns to off with inline prompt: "Enable notifications in your device settings to receive reminders." + "Check settings" link opening app system settings.
**And** when a toggle is on, a lead-time chip selector (AnimatedSize expand, 200ms) appears below: 2h / 6h / 12h / 1 day / 3 days — default 1 day; selected chip filled `primary`, others outlined `neutral_300`.
**And** turning a toggle off cancels all scheduled notifications for that type via `CancelNotificationUseCase` (FR-029); lead-time selector collapses (AnimatedSize, 200ms).
**And** `NotificationService` uses `flutter_local_notifications` with `UNUserNotificationCenter` (iOS) and `AlarmManager` exact alarms (Android); no FCM in either build flavor.
**And** `NotificationNotifier` watches `predictionsNotifierProvider`; whenever predicted dates change, it reschedules all enabled notifications automatically.
**And** notification config persisted in `shared_preferences` (type, leadTime, enabled — no health data).
**And** all strings in `app_en.arb` and `app_fr.arb`.

### Story 4.2: Medication & Supplement Reminders

As a user,
I want to create named reminders for my medications or supplements with a custom recurrence and lead time,
So that I never miss taking something without relying on an external calendar or network service.

**Acceptance Criteria:**

**Given** `NotificationSettingsScreen` is extended with medication reminder support,
**When** I tap "Add reminder" in the Notifications screen,
**Then** a modal dialog appears with: a name `TextField` (e.g., "Iron supplement"), a recurrence selector (Daily / Weekly / Every other day), a time picker (system time picker), and a lead-time chip row (2h / 6h / 12h / 1 day / 3 days).
**And** tapping "Save" creates a new `NotificationRow` for the reminder, persists config in `shared_preferences`, and schedules the recurring notification via `ScheduleNotificationsUseCase`.
**And** each user-created reminder row supports toggle on/off and lead-time change, identical in behavior to cycle event rows.
**And** tapping a trash icon on a reminder row shows: "Delete reminder?" with "Delete" (destructive) / "Cancel"; confirming calls `CancelNotificationUseCase` and removes the row.
**And** the name field validates: 1–40 characters; empty name blocks save.
**And** medication notifications fire at scheduled time minus lead time on the selected recurrence; the reminder name appears in the notification title.
**And** all scheduling remains local-only — no network calls, no FCM regardless of build flavor.
**And** all strings in `app_en.arb` and `app_fr.arb`.

---

## Epic 5: App Security, Settings & Information

Users can protect their health data with app lock (PIN / biometric / password + configurable grace period), customise the app (theme, language), and access privacy commitments, developer manifesto, and bug reporting.

### Story 5.1: Settings Screen

As a user,
I want to customise the app's appearance and language from a dedicated settings screen,
So that the app adapts to my preferences without requiring a restart.

**Acceptance Criteria:**

**Given** `SettingsScreen` is implemented (Tab 4, replacing the Story 1.4 placeholder),
**When** I open the Settings tab,
**Then** the screen shows: **Appearance** (theme: Light / Dark / System default), **Language** (EN / FR — manual override, NFR-014), **Security** (App Lock row — shows "Disabled", navigates to App Lock setup in Story 5.2), **Notifications** (row → `NotificationSettingsScreen`).
**And** selecting a theme applies immediately; `settingsNotifierProvider` persists the choice; `MaterialApp` rebuilds via `ref.watch`.
**And** selecting a language changes the app locale immediately; if "System default" is active, `MaterialApp.locale` follows device locale (fallback to EN if unsupported).
**And** the App Lock row shows current status ("Enabled" / "Disabled") as a read-only indicator in this story; tapping it will be wired to `AppLockSetupFlow` in Story 5.2.
**And** all settings persisted in `shared_preferences` via `settingsNotifierProvider`: theme, locale, hasSeenPrivacyScreen, appLockEnabled, gracePeriod — no health data.
**And** all text containers use flexible height; settings rows support text scaling to 200% without truncation.
**And** all strings in `app_en.arb` and `app_fr.arb`.

### Story 5.2: App Lock — Setup & Authentication

As a user,
I want to protect access to my health data with a PIN, password, or biometric lock that activates automatically when I leave the app,
So that no one can see my cycle data if they pick up my phone.

**Acceptance Criteria:**

**Given** the Settings screen (Story 5.1) exists with an App Lock row,
**When** I tap the App Lock row and enable it,
**Then** `AppLockSetupFlow` opens as a modal multi-step flow: Step 1 — choose method (PIN / Alphanumeric password / Biometric); Step 2 — set PIN (enter 4–6 digit PIN + confirm) or password (enter + confirm) or register biometric via `local_auth`; Step 3 — choose grace period (Immediately / After 1 min / After 5 min).
**And** confirming setup persists `appLockEnabled = true`, the chosen method, and grace period in `settingsNotifierProvider` (`shared_preferences`); triggers `startupStateProvider` to include lock checks.
**And** `AppLockScreen` (replacing the Story 1.4 placeholder) renders full-screen with no navigation chrome: app icon (80dp centered), app name in `headline_small`, auth prompt in `body_medium`.
**And** if biometric is configured and available, the biometric prompt fires automatically on screen display (no user tap) via `local_auth`.
**And** biometric success: fade transition to `MainNavigation`.
**And** biometric failure or unavailable: PIN pad (3-column number grid, 60dp × 60dp cells, `rounded.md`) or password `TextFormField` (obscured, show/hide toggle) appears inline as fallback (FR-032).
**And** correct PIN/password: fade transition to `MainNavigation`; `HapticFeedback.lightImpact()` fires.
**And** 5 consecutive wrong attempts → 30-second lockout with visible countdown; further input blocked during lockout.
**And** `AppLifecycleListener` triggers re-lock check on app resume; if grace period elapsed since backgrounding, `appLockNotifierProvider` sets `isLocked = true` (FR-033).
**And** grace period options: Immediately / After 1 min / After 5 min.
**And** from the Settings App Lock row, the user can disable App Lock (confirmation dialog) or change method/PIN (re-authentication required before change).
**And** all strings in `app_en.arb` and `app_fr.arb`.

### Story 5.3: Info Screen

As a user,
I want to read the app's privacy commitments, understand why it was built, and report bugs — all from within the app,
So that I can verify the app's privacy claims and contribute to its improvement.

**Acceptance Criteria:**

**Given** `InfoScreen` is implemented (Tab 3, replacing the Story 1.4 placeholder),
**When** I open the Info tab,
**Then** the screen contains 3 `InfoCard` components in a scrollable list.
**And** **Card 1 — Privacy commitments**: `title_large` header "Privacy" in `colors.primary`; `body_large` body covering: local-only storage, no internet permission, no account, AES-256 encryption, open-source code; medical disclaimer in `body_small` `neutral_500`: "Period Tracker is not a medical device and must not be relied upon as a method of contraception." (FR-038, NFR-017).
**And** **Card 2 — Developer manifesto**: `title_large` header "Why this exists" in `colors.primary`; body explaining the problem with data-selling apps and the value of privacy-first health tooling (FR-039).
**And** **Card 3 — Bug reporting**: `title_large` header "Report a bug" in `colors.primary`; explanation + tappable "Report a bug" row with external link icon that calls `url_launcher` to open the project issue tracker URL in the system browser (FR-040).
**And** each `InfoCard`: `rounded.lg`, `neutral_50` bg (light) / `dark_surface` (dark), 1dp elevation (light) / tonal dark, 16dp internal padding.
**And** Info tab accessible from `BottomNavigationBar` at all times (FR-041).
**And** all text containers use flexible height; content scales to 200% without truncation.
**And** bug reporting row semantic label: "Report a bug, opens in browser."
**And** all strings in `app_en.arb` and `app_fr.arb`.
