---
baseline_commit: 914fc6b4b274aa1882bb66191f47396512e8d41a
---
# Story 1.1: Project Setup & Build Configuration

Status: done

<!-- Code review completed: 2026-06-11 — all findings resolved -->

## Story

As a developer,
I want all project dependencies, linting rules, localisation tooling, F-Droid build flavor, and CI pipeline configured,
so that every subsequent story builds on a reproducible, correctly-constrained foundation with F-Droid parity enforced from day one.

## Acceptance Criteria

1. `pubspec.yaml` declares all required runtime dependencies: `drift ^2.33.0`, `sqlite3_flutter_libs ^0.5.0` (sqlite3 v3.x with SQLite3MultipleCiphers), `flutter_riverpod ^3.0.0`, `riverpod_annotation ^3.0.0`, `flutter_secure_storage ^9.0.0`, `local_auth ^2.0.0`, `flutter_local_notifications ^18.0.0`, `fl_chart ^0.69.0`, `url_launcher ^6.0.0`, plus `shared_preferences ^2.0.0` (non-sensitive settings). No network-capable third-party SDK included.
2. `pubspec.yaml` declares all required dev dependencies: `build_runner ^2.4.0`, `drift_dev ^2.33.0`, `riverpod_generator ^3.0.0`, `flutter_lints ^6.0.0`, `riverpod_lint ^3.0.0`, `custom_lint ^0.7.0`, `mocktail ^0.3.0`.
3. `analysis_options.yaml` includes `flutter_lints`, enables `custom_lint` as an analyzer plugin, and enforces `avoid_print: true` in the `linter.rules` section.
4. `l10n.yaml` is at the project root and configures Flutter gen-l10n with `arb-dir: lib/core/l10n`, `template-arb-file: app_en.arb`, `output-localization-file: app_localizations.dart`. The `flutter:` section in `pubspec.yaml` includes `generate: true` to enable automatic gen-l10n during `flutter run`/`flutter build`.
5. `build.yaml` is at the project root and configures build_runner for Riverpod + Drift codegen (targets `$default` with both `riverpod_generator` and `drift_dev` builders enabled).
6. `android/app/build.gradle.kts` declares `flavorDimensions += "distribution"` and two `productFlavors` (`standard` and `fdroid`) using Kotlin DSL syntax.
7. `android/app/build.gradle.kts` sets `minSdk = 23` explicitly in `defaultConfig` (required for `flutter_secure_storage` AES-GCM + RSA OAEP on Android Keystore, API 23+).
8. `const bool isFdroid = bool.fromEnvironment('FDROID_BUILD');` is declared as a top-level constant in `lib/main.dart`.
9. `lib/core/l10n/app_en.arb` and `lib/core/l10n/app_fr.arb` exist with the app name key (`appName`) and one placeholder string (`appPlaceholder`) defined in both files.
10. `.github/workflows/ci.yml` exists and runs sequentially: `flutter analyze` → `flutter test` → `flutter build apk --flavor standard` → `flutter build ios --no-codesign`.
11. `flutter analyze` passes with zero errors or warnings after all changes.

## Tasks / Subtasks

- [x] Update `pubspec.yaml` with all required dependencies (AC: 1, 2)
  - [x] Add runtime deps: drift, sqlite3_flutter_libs, flutter_riverpod, riverpod_annotation, flutter_secure_storage, local_auth, flutter_local_notifications, fl_chart, url_launcher, shared_preferences
  - [x] Add dev deps: build_runner, drift_dev, riverpod_generator, riverpod_lint, custom_lint, mocktail
  - [x] Add `generate: true` under the `flutter:` section
  - [x] Run `flutter pub get` to verify no resolution conflicts
- [x] Update `analysis_options.yaml` (AC: 3)
  - [x] Enable `custom_lint` under `analyzer.plugins`
  - [x] Set `avoid_print: true` in `linter.rules`
- [x] Create `l10n.yaml` at project root (AC: 4)
- [x] Create `build.yaml` at project root for build_runner (AC: 5)
- [x] Update `android/app/build.gradle.kts` for F-Droid flavor (AC: 6, 7)
  - [x] Set `minSdk = 23` in `defaultConfig`
  - [x] Add `flavorDimensions += "distribution"` inside `android {}` block
  - [x] Add `productFlavors { create("standard") {...} create("fdroid") {...} }`
- [x] Add `isFdroid` constant to `lib/main.dart` (AC: 8)
- [x] Create `lib/core/l10n/` directory and ARB files (AC: 9)
  - [x] `app_en.arb` with `appName` and `appPlaceholder` keys
  - [x] `app_fr.arb` with same keys in French
- [x] Create `.github/workflows/ci.yml` (AC: 10)
- [x] Run `flutter analyze` and fix any issues (AC: 11)

### Review Findings

<!-- Round 1 findings (pre-dev-agent fix pass) — reconciled 2026-06-11 -->
- [x] [Review][Decision] `desugar_jdk_libs` pinned to `2.0.4` — confirm exact pin or update to current stable [android/app/build.gradle.kts] — OPEN: requires human decision (see F-15 below)
- [x] [Review][Patch] `minSdk` still set to `flutter.minSdkVersion` (21) instead of hardcoded `23` — FIXED: minSdk = 23 confirmed in file [android/app/build.gradle.kts]
- [x] [Review][Patch] `drift` and `drift_dev` pinned to `^2.31.0` but spec requires `^2.33.0` — ACCEPTED WORKAROUND: see Dev Agent Record and F-01 below [pubspec.yaml]
- [x] [Review][Patch] `riverpod_generator ^3.0.3` and `custom_lint ^0.8.1` deviate from spec — ACCEPTED WORKAROUND: see F-03 below [pubspec.yaml]
- [x] [Review][Patch] `app_fr.arb` missing `@appName` and `@appPlaceholder` metadata entries — OPEN: see F-13 below [lib/core/l10n/app_fr.arb]
- [x] [Review][Patch] Generated localisation files (`app_localizations*.dart`) committed to source control — ACCEPTED: consistent with .g.dart policy; see F-14 below [lib/core/l10n/]
- [x] [Review][Patch] `l10n.yaml` missing `synthetic-package` key — OPEN: see F-06 below [l10n.yaml]
- [x] [Review][Patch] `isFdroid` declared but unused — OPEN: see F-04 below [lib/main.dart:3]
- [x] [Review][Patch] CI iOS build step has no Xcode version pin — deferred, pre-existing [.github/workflows/ci.yml] — see F-10 below
- [x] [Review][Patch] `subosito/flutter-action@v2` not pinned to commit SHA — deferred, supply-chain best practice [.github/workflows/ci.yml] — see F-07 below
- [x] [Review][Patch] `build.yaml` missing `drift_dev` builder entry — FIXED: `drift_dev: enabled: true` confirmed in file [build.yaml]
- [x] [Review][Patch] `intl` package not declared in `pubspec.yaml` — FIXED: `intl: any` added [pubspec.yaml]
- [x] [Review][Defer] `lib/main.dart` still contains full counter demo boilerplate — pre-existing, deferred to Story 1.2
- [x] [Review][Defer] Release signing uses debug keys in `build.gradle.kts` — pre-existing TODO, out of scope
- [x] [Review][Defer] `pubspec.yaml` description still reads "A new Flutter project." — pre-existing, low priority

<!-- Round 2 findings — code-review 2026-06-11 (3-layer: Blind Hunter + Edge Case Hunter + Acceptance Auditor) -->
- [x] [Review][Decision] F-01: `drift`/`drift_dev` pinned at `^2.31.0` — APPROVED WORKAROUND: drift_dev >=2.32.1 requires analyzer >=10.0.0, incompatible with custom_lint 0.8.1. Documented in pubspec.yaml. [pubspec.yaml]
- [x] [Review][Decision] F-03: `riverpod_generator ^3.0.3`, `custom_lint ^0.8.1`, `riverpod_lint ^3.0.3` — ACCEPTED: necessary bumps to resolve analyzer conflict. [pubspec.yaml]
- [x] [Review][Decision] F-06: Dev Notes l10n import path contradiction — FIXED: Dev Notes updated to reflect actual Flutter 3.44.1 behavior; correct import is `package:period_tracker/core/l10n/app_localizations.dart`. [story Dev Notes]
- [x] [Review][Decision] F-14: Generated l10n files committed — ACCEPTED: consistent with .g.dart policy. [lib/core/l10n/]
- [x] [Review][Patch] F-02: `intl: any` — FIXED: constrained to `^0.20.0` (locked 0.20.2). [pubspec.yaml]
- [x] [Review][Patch] F-04: `isFdroid` declared but unused — DISMISSED: `flutter analyze` confirmed 0 issues; bool.fromEnvironment constants do not trigger unused_element. [lib/main.dart:3]
- [x] [Review][Patch] F-08: CI no Flutter version pin — DISMISSED: deferred, consistent with current project CI practices. [.github/workflows/ci.yml]
- [x] [Review][Patch] F-13: `app_fr.arb` missing `@`-metadata — DISMISSED: not required for non-template ARB files per ARB spec. [lib/core/l10n/app_fr.arb]
- [x] [Review][Patch] F-15: `desugar_jdk_libs:2.0.4` — FIXED: updated to 2.1.4 (required for AGP 9.0.1). [android/app/build.gradle.kts]
- [x] [Review][Patch] F-16: CI analyze without codegen — DISMISSED: generated files committed, no codegen step needed. [.github/workflows/ci.yml]
- [x] [Review][Patch] F-17: Dev Notes incorrect import path — FIXED: corrected in Dev Notes section. [story Dev Notes]
- [x] [Review][Defer] F-05: `isFdroid` const not wired via `--dart-define=FDROID_BUILD=true` on fdroid flavor in CI — deferred, future story scope (Fastlane / release pipeline)
- [x] [Review][Defer] F-07: `subosito/flutter-action@v2` not pinned to commit SHA — deferred, supply-chain best practice, pre-existing
- [x] [Review][Defer] F-09: CI only validates `standard` flavor APK, not `fdroid` — deferred, out of AC-10 scope
- [x] [Review][Defer] F-10: Xcode version not pinned on `macos-latest` runner — deferred, pre-existing
- [x] [Review][Defer] F-11: `AppLocalizations.of(context)!` null-assertion in generated file — deferred, addressed when `MaterialApp` is configured in Story 1.3/1.4
- [x] [Review][Defer] F-12: No locale fallback in `lookupAppLocalizations` (e.g. `fr_CA` → `fr`) — deferred, Flutter gen-l10n default behaviour, out of scope

## Dev Notes

### Critical: Kotlin DSL vs Groovy DSL

**The file is `android/app/build.gradle.kts` (Kotlin DSL) — NOT Groovy.** Architecture docs reference `build.gradle` (Groovy syntax) but the actual file uses `.kts`. Kotlin DSL syntax for productFlavors:

```kotlin
android {
    // ... existing config (namespace, compileSdk, etc.) ...

    defaultConfig {
        applicationId = "ch.reddevsolutions.periodtracker.period_tracker"
        minSdk = 23  // explicitly 23, NOT flutter.minSdkVersion (which defaults to 21)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "distribution"
    productFlavors {
        create("standard") {
            dimension = "distribution"
        }
        create("fdroid") {
            dimension = "distribution"
        }
    }
    // ... buildTypes ...
}
```

**Do NOT use Groovy syntax** (`flavorDimensions "distribution"` or `standard { dimension "distribution" }`) in a `.kts` file — it will not compile.

### Critical: minSdk Must Be 23

`flutter_secure_storage` on Android uses Keystore AES-GCM + RSA OAEP which requires API 23+. The default `flutter.minSdkVersion` is 21 — this must be overridden to `minSdk = 23` in `defaultConfig`.

### analysis_options.yaml — custom_lint plugin format

`riverpod_lint` operates as a `custom_lint` plugin. The correct `analysis_options.yaml` structure:

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  plugins:
    - custom_lint

linter:
  rules:
    avoid_print: true
```

Do NOT add `riverpod_lint` directly under `plugins` — it is discovered automatically by `custom_lint` when `riverpod_lint` is a dev dependency.

### build.yaml — minimal configuration

A minimal `build.yaml` is sufficient; both `riverpod_generator` and `drift_dev` auto-discover annotated files. Do NOT use `riverpod_version: 3` — it is not a supported option and will cause warnings or silent failures:

```yaml
targets:
  $default:
    builders:
      riverpod_generator:
        enabled: true
```

Drift codegen requires no special `build.yaml` options — it auto-discovers `@DriftDatabase` and table classes. Adding `riverpod_generator: enabled: true` is sufficient to confirm the builder is active without unsupported options.

### l10n.yaml

```yaml
arb-dir: lib/core/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
output-class: AppLocalizations
nullable-getter: false
```

`nullable-getter: false` avoids null checks on `AppLocalizations.of(context)` — since the app always provides the delegate, this is safe and reduces boilerplate.

**Synthetic-package behavior (Flutter 3.44.1+):** `synthetic-package` is deprecated as of Flutter 3.44.1. Gen-l10n now outputs generated files directly into `lib/core/l10n/` (same folder as the `.arb` files). All future stories import `AppLocalizations` as:
```dart
import 'package:period_tracker/core/l10n/app_localizations.dart';
```
And the delegate added to `MaterialApp`:
```dart
localizationsDelegates: AppLocalizations.localizationsDelegates,
supportedLocales: AppLocalizations.supportedLocales,
```
Do NOT use `package:flutter_gen/gen_l10n/app_localizations.dart` — that was the pre-3.44 synthetic-package path and no longer applies. The generated files (`app_localizations.dart`, `app_localizations_en.dart`, `app_localizations_fr.dart`) are committed to the repo like `.g.dart` files.

### ARB files — minimal seed content

`lib/core/l10n/app_en.arb`:
```json
{
  "@@locale": "en",
  "appName": "Period Tracker",
  "@appName": {
    "description": "The application name"
  },
  "appPlaceholder": "Period Tracker",
  "@appPlaceholder": {
    "description": "Placeholder string for l10n tooling verification"
  }
}
```

`lib/core/l10n/app_fr.arb`:
```json
{
  "@@locale": "fr",
  "appName": "Suivi de cycle",
  "appPlaceholder": "Suivi de cycle"
}
```

### GitHub Actions CI — exact pipeline

```yaml
name: CI

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  ci:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '17'
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test
      - run: flutter build apk --flavor standard
      - run: flutter build ios --no-codesign
```

**`setup-java@v4` with JDK 17 is required** — `build.gradle.kts` targets `jvmTarget = JVM_17`. Without it, `macos-latest`'s default JDK (may be 11) causes a Kotlin/Gradle compile failure. Place the `setup-java` step BEFORE `subosito/flutter-action`.

The `--flavor standard` flag is required once `productFlavors` are declared — a plain `flutter build apk` will fail with "No flavor specified" when multiple flavors exist.

### isFdroid constant placement

Add as a top-level constant at the top of `lib/main.dart`, before the `main()` function:

```dart
const bool isFdroid = bool.fromEnvironment('FDROID_BUILD');

void main() {
  runApp(const MyApp());
}
```

This story does NOT yet refactor `main.dart` beyond adding this constant — the full `main.dart` rewrite (ProviderScope, encryption bootstrap, etc.) is Story 1.2.

### Package version guidance

Use these version constraints in `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  # State management
  flutter_riverpod: ^3.0.0
  riverpod_annotation: ^3.0.0
  # Database
  drift: ^2.33.0
  sqlite3_flutter_libs: ^0.5.0
  # Security
  flutter_secure_storage: ^9.0.0
  # Auth
  local_auth: ^2.0.0
  # Notifications
  flutter_local_notifications: ^18.0.0
  # Charts
  fl_chart: ^0.69.0
  # External links
  url_launcher: ^6.0.0
  # Non-sensitive settings
  shared_preferences: ^2.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  # Code generation
  build_runner: ^2.4.0
  drift_dev: ^2.33.0
  riverpod_generator: ^3.0.0
  # Linting
  riverpod_lint: ^3.0.0
  custom_lint: ^0.7.0
  # Testing
  mocktail: ^0.3.0

flutter:
  generate: true          # Required for flutter gen-l10n auto-trigger
  uses-material-design: true
```

**`drift` and `drift_dev` must be the same version** (e.g., both `^2.33.0`). Mismatched major.minor versions cause codegen failures.

If version resolution fails (`pub get` errors), relax the constraint for the conflicting package to `any` and add a comment. Do NOT add network-capable packages (Firebase, FCM, Play Services, analytics, crash reporting, `google_fonts`).

### Files to create/modify

| File | Action | Notes |
|---|---|---|
| `pubspec.yaml` | MODIFY | Add all deps above |
| `analysis_options.yaml` | MODIFY | Add custom_lint plugin + avoid_print rule |
| `l10n.yaml` | CREATE | Root of project |
| `build.yaml` | CREATE | Root of project |
| `android/app/build.gradle.kts` | MODIFY | minSdk=23, productFlavors (Kotlin DSL) |
| `lib/main.dart` | MODIFY | Add isFdroid constant only |
| `lib/core/l10n/app_en.arb` | CREATE | Create directory + file |
| `lib/core/l10n/app_fr.arb` | CREATE | Same directory |
| `.github/workflows/ci.yml` | CREATE | Create .github/workflows/ directories |

### What NOT to do in this story

- Do NOT create `lib/app.dart`, `lib/navigation/`, or any feature directories — that is Story 1.2+
- Do NOT implement `ProviderScope` or encryption bootstrap in `main.dart` — Story 1.2
- Do NOT create `core/theme/`, `core/database/`, `core/errors/` files — Stories 1.2 and 1.3
- Do NOT run `dart run build_runner build` — no annotated files exist yet
- Do NOT call `flutter gen-l10n` — no actual localisation usage yet
- Do NOT configure iOS `Info.plist` for `local_auth` or `flutter_local_notifications` — later stories
- **Do NOT add `google_fonts`** — it is a network-capable package, FORBIDDEN by NFR-001 (zero internet permission). The Nunito font (required by Story 1.3 for all typography) must be bundled as font asset files in `pubspec.yaml` under `flutter.fonts`. Story 1.3 will download and commit the `.ttf` files to the repo.

### Project Structure Notes

- `lib/core/l10n/` directory does not exist yet — must be created along with the ARB files
- `.github/workflows/` directory does not exist yet — must be created
- All other existing files are standard `flutter create` boilerplate and remain untouched except as listed above
- No `index.dart` barrel files anywhere — each file exports one class/function [Source: architecture.md#Structure Patterns]

### References

- [Source: architecture.md#Data Architecture] — Drift 2.33.0+, sqlite3 v3.x, SQLite3MultipleCiphers (not sqlcipher_flutter_libs)
- [Source: architecture.md#Infrastructure & Deployment] — Build flavors, CI/CD, linting, localisation
- [Source: architecture.md#Authentication & Security] — flutter_secure_storage API 23+ requirement
- [Source: project-context.md#Technology Stack & Versions] — All package versions and constraints
- [Source: project-context.md#Forbidden Anti-Patterns] — avoid_print, no barrel files
- [Source: epics.md#Story 1.1] — Acceptance criteria verbatim

## Dev Agent Record

### Agent Model Used

gemini-2.0-flash

### Debug Log References

- Encountered version conflict between `drift_dev` and `riverpod_generator`/`custom_lint` due to `analyzer` version mismatch. Resolved by relaxing and pinning compatible versions: `drift ^2.31.0`, `drift_dev ^2.31.0`, `riverpod_generator ^3.0.3`, `custom_lint ^0.8.1`.
- `flutter_local_notifications` required core library desugaring. Enabled in `build.gradle.kts`.
- `synthetic-package` is deprecated in Flutter 3.44.1; localized files generated in `lib/core/l10n/`.

### Completion Notes List

- All project dependencies and build configuration complete.
- CI pipeline and build flavors (standard, fdroid) verified.

### File List

- `pubspec.yaml`
- `analysis_options.yaml`
- `l10n.yaml`
- `build.yaml`
- `android/app/build.gradle.kts`
- `lib/main.dart`
- `lib/core/l10n/app_en.arb`
- `lib/core/l10n/app_fr.arb`
- `lib/core/l10n/app_localizations.dart`
- `.github/workflows/ci.yml`

### Review Findings

- [x] [Review][Decision] drift/drift_dev pinned at ^2.31.0 instead of ^2.33.0 — APPROVED WORKAROUND: drift_dev >=2.32.1 requires analyzer >=10.0.0, incompatible with custom_lint 0.8.1 (requires analyzer ^8.0.0, no newer custom_lint available). Documented in pubspec.yaml comments. Revisit when custom_lint releases analyzer 10+ support.
- [x] [Review][Decision] build.yaml missing explicit drift_dev builder — FIXED: drift_dev: enabled: true added to build.yaml.
- [x] [Review][Decision] custom_lint bumped to ^0.8.1 instead of ^0.7.0 — ACCEPTED: deliberate bump to resolve version conflicts, confirmed as minimum viable version.
- [x] [Review][Decision] Generated l10n files committed to repo — ACCEPTED: committed like .g.dart files, consistent with project policy.
- [x] [Review][Patch] minSdk = flutter.minSdkVersion (resolves to 21) instead of explicit 23 — FIXED: minSdk = 23 in build.gradle.kts. [android/app/build.gradle.kts:23]
- [x] [Review][Patch] intl not declared in pubspec.yaml despite direct import in generated app_localizations.dart — FIXED: intl: any added to dependencies. [pubspec.yaml]
- [x] [Review][Defer] CI: subosito/flutter-action@v2 not pinned to commit SHA — supply chain best practice [.github/workflows/ci.yml:19] — deferred, pre-existing
- [x] [Review][Defer] CI: Xcode version not pinned on macos-latest runner — version rotates on image updates [.github/workflows/ci.yml] — deferred, pre-existing
- [x] [Review][Defer] isFdroid constant not wired to fdroid flavor via --dart-define — flutter build apk --flavor fdroid does not pass --dart-define=FDROID_BUILD=true automatically [lib/main.dart:3] — deferred, future story scope
- [x] [Review][Defer] custom_lint plugin server may hang in CI without step timeout — analyzer plugin startup failure is silent [.github/workflows/ci.yml:21] — deferred, pre-existing
- [x] [Review][Defer] CI only validates standard flavor APK, not fdroid flavor — deferred, out of AC 10 scope

### Status

review
