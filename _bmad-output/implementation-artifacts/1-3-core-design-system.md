---
baseline_commit: 914fc6b4b274aa1882bb66191f47396512e8d41a
---

# Story 1.3: Core Design System

Status: done

## Story

As a user,
I want the app to have a polished, consistent visual identity from the very first screen,
so that Period Tracker feels trustworthy and high-quality immediately.

## Acceptance Criteria

1. `lib/core/theme/app_colors.dart` defines all 30 color tokens from DESIGN.md as `static const Color` fields on `AppColors`:
   - **Primary (4):** `primary` (#800080), `primaryLight` (#CC80CC), `primarySurfaceTint` (#F5EAF5), `primaryDark` (#5C005C)
   - **Secondary (3):** `secondary` (#E8729A), `secondaryLight` (#F5B8CE), `secondarySurface` (#FDF0F5)
   - **Phase colors (4):** `phaseMenstruation` (#D4547A), `phaseFollicular` (#7986CB), `phaseOvulation` (#FF8A65), `phaseLuteal` (#AB47BC)
   - **Phase tints (4):** `phaseMenstruationTint` (#FDEDF2), `phaseFollicularTint` (#EEF0FB), `phaseOvulationTint` (#FFF0EB), `phaseLutealTint` (#F8EBF9)
   - **Neutrals (6):** `neutral900` (#1A1225), `neutral700` (#4A3D56), `neutral500` (#7A6D85), `neutral300` (#BDB4C6), `neutral100` (#EDE8F2), `neutral50` (#FAF7FC)
   - **Semantic (4):** `error` (#C62828), `warning` (#E65100), `success` (#2E7D32), `irregularFlag` (#FF5722)
   - **Dark surfaces (4):** `darkBackground` (#0F0A14), `darkSurface` (#1C1224), `darkSurfaceElevated` (#271A33), `darkSurfaceHighest` (#31224A)

2. `lib/core/theme/app_text_styles.dart` defines `AppTextStyles` with 15 static `TextStyle` constants (all with `fontFamily: 'Nunito'`) plus a static `TextTheme get textTheme` that maps them to Material 3 roles. Font weights: 400=`FontWeight.w400`, 600=`FontWeight.w600`, 700=`FontWeight.w700`. Line height is set via `height` = (line_height_px / font_size_px).

3. `lib/core/theme/app_theme.dart` exports:
   - `AppTheme.light()` → `ThemeData` with `useMaterial3: true`, light `ColorScheme`, Nunito text theme, shape themes
   - `AppTheme.dark()` → `ThemeData` with `useMaterial3: true`, dark `ColorScheme` using dark surface tokens, Nunito text theme
   - `class AppSpacing` with 7 typed `static const double` constants
   - `class AppRadius` with 6 typed `static const double` constants

4. In dark mode `ThemeData`: `colorScheme.brightness == Brightness.dark`, `colorScheme.primary == AppColors.primaryLight`, `colorScheme.surface == AppColors.darkSurface`, `scaffoldBackgroundColor == AppColors.darkBackground`. Phase tints are NOT stored in AppColors for dark — the convention (phase color at 15% opacity on `AppColors.darkSurface`) is applied in feature widgets directly via `phaseColor.withValues(alpha: 0.15)`.

5. `lib/app.dart` defines `PeriodTrackerApp extends StatelessWidget`:
   - `MaterialApp(theme: AppTheme.light(), darkTheme: AppTheme.dark(), themeMode: ThemeMode.system, localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales)`
   - Placeholder `home: const Scaffold(body: Center(child: Text('Period Tracker Foundation')))` — replaced in Story 1.4.

6. `lib/main.dart` updated: `MyApp` class removed; `child: const MyApp()` replaced with `child: const PeriodTrackerApp()` (import `app.dart`). `isFdroid` constant preserved.

7. Nunito font files (Regular/400, SemiBold/600, Bold/700) bundled in `assets/fonts/` and declared in `pubspec.yaml`. `flutter analyze` passes with zero errors.

8. `test/core/theme/app_theme_test.dart` verifies: `AppTheme.light()` is `Brightness.light`, `AppTheme.dark()` is `Brightness.dark`, `AppColors.primary == const Color(0xFF800080)`, `AppColors.darkSurface == const Color(0xFF1C1224)`, `AppTextStyles.displayLarge.fontSize == 57`, `AppTextStyles.headlineLarge.fontWeight == FontWeight.w700`, `AppSpacing.screenHorizontalPadding == 20.0`, `AppRadius.pill == 9999.0`.

## Tasks / Subtasks

- [x] Task 1: Download and bundle Nunito font (PREREQUISITE — do this first) (AC: 7)
  - [x] Download "Nunito" family from fonts.google.com → expand zip → copy `static/` files: `Nunito-Regular.ttf`, `Nunito-SemiBold.ttf`, `Nunito-Bold.ttf` into `assets/fonts/`
  - [x] Update `pubspec.yaml` — add `assets:` section with `assets/fonts/` glob AND declare fonts under `flutter.fonts:` (see Dev Notes for exact yaml)
  - [x] Run `flutter pub get` and confirm `flutter analyze` has no missing-font errors

- [x] Task 2: Create `lib/core/theme/app_colors.dart` (AC: 1)
  - [x] Define `abstract final class AppColors` (non-instantiable)
  - [x] Add all 30 `static const Color` tokens — see complete hex table in Dev Notes
  - [x] No methods, no dark-mode helpers — just constants

- [x] Task 3: Create `lib/core/theme/app_text_styles.dart` (AC: 2)
  - [x] Define `abstract final class AppTextStyles`
  - [x] Add 15 `static const TextStyle` fields using exact values from pre-computed table in Dev Notes
  - [x] Add `static TextTheme get textTheme` mapping all 15 to Material 3 `TextTheme` slots

- [x] Task 4: Create `lib/core/theme/app_theme.dart` (AC: 3, 4)
  - [x] Define `abstract final class AppTheme`
  - [x] Implement `static ThemeData light()` using light `ColorScheme` (see Dev Notes)
  - [x] Implement `static ThemeData dark()` using dark `ColorScheme` + `scaffoldBackgroundColor: AppColors.darkBackground`
  - [x] Apply shape themes: `cardTheme` (lg=16), `bottomSheetTheme` (xl=24 top), `chipTheme` (pill)
  - [x] Define `abstract final class AppSpacing` with 7 spacing constants
  - [x] Define `abstract final class AppRadius` with 6 radius constants

- [x] Task 5: Create `lib/app.dart` (AC: 5)
  - [x] Extract `MyApp` → rename to `PeriodTrackerApp` in new file `lib/app.dart`
  - [x] Replace `ThemeData(colorScheme: ColorScheme.fromSeed(...))` with `AppTheme.light()` / `AppTheme.dark()`
  - [x] Add `darkTheme:`, `themeMode: ThemeMode.system`
  - [x] Add `localizationsDelegates:` and `supportedLocales:` from `AppLocalizations`
  - [x] Keep placeholder `home:` (Story 1.4 replaces it)

- [x] Task 6: Update `lib/main.dart` (AC: 6)
  - [x] Add `import 'app.dart';`
  - [x] Replace `child: const MyApp()` with `child: const PeriodTrackerApp()`
  - [x] Remove `MyApp` class definition (now in `app.dart`)
  - [x] Confirm `isFdroid` constant still present

- [x] Task 7: Tests (AC: 8)
  - [x] Create `test/core/theme/app_theme_test.dart`
  - [x] Add `group('AppColors')` spot-checks for primary and darkSurface
  - [x] Add `group('AppTheme')` checks: brightness, useMaterial3, dark primary, dark surface
  - [x] Add `group('AppTextStyles')` checks: displayLarge fontSize, headlineLarge fontWeight, fontFamily
  - [x] Add `group('AppSpacing')` checks: screenHorizontalPadding, baseUnit

### Review Findings

- [x] [Review][Defer] `app_theme.dart` exports three primary classes (`AppSpacing`, `AppRadius`, `AppTheme`) — spec-authorized grouping; accepted as intentional exception to one-class-per-file rule since the three classes are functionally coupled [`lib/core/theme/app_theme.dart`]
- [x] [Review][Patch] `DatabaseException` catch silently deletes all user data without consent or confirmation; additionally `AppDatabase.deleteFile()` can throw (`FileSystemException`, `PathNotFoundException`), blocking the fallback `runApp` and leaving a blank screen [`lib/main.dart` — `on DatabaseException` block]
- [x] [Review][Patch] Orphaned encryption key after DB deletion — `EncryptionService.deleteKey()` (or equivalent) not called after `AppDatabase.deleteFile()`, causing crash loop on next cold start [`lib/main.dart` — `on DatabaseException` handler]
- [x] [Review][Patch] Database opened before lifecycle listener attached — rapid app exit between `AppDatabase.open(key)` and `_lifecycleListener =` assignment leaves SQLite WAL in a dirty state [`lib/main.dart` ~lines 18–23]
- [x] [Review][Patch] Non-`DatabaseException` (e.g. `PlatformException`, `StateError`) from `EncryptionService.init()` propagates uncaught, producing a blank/black screen [`lib/main.dart` — `try` block]
- [x] [Review][Patch] Raw `e.message` from `DatabaseException` surfaced directly in the error UI — leaks SQLite internals (paths, schema hints, cipher info) to the user [`lib/main.dart` — `MaterialApp` error widget]
- [x] [Review][Patch] `_lifecycleListener` top-level global never disposed — overwritten without `.dispose()` on hot-restart, leaking the native-side listener registration [`lib/main.dart` ~line 12]
- [x] [Review][Patch] Extra Nunito font variants inflate app size — `assets/fonts/` glob bundles ~13 unregistered `.ttf` files (Black, ExtraBold, Italic, etc.) that are not declared in the `fonts:` section and provide zero benefit [`pubspec.yaml` — `assets:` + `fonts:` sections]
- [x] [Review][Patch] Widget smoke test uses single `pumpWidget` without `pumpAndSettle()` — `GlobalMaterialLocalizations.delegate` loads asynchronously; localization may not fully initialize on the first frame [`test/widget_test.dart`]
- [x] [Review][Defer] Wrong-key scenario on Android backup restore (keychain cleared, DB file survives) — unhandled `DriftWrappedException` on first query; deferred, pre-existing architectural gap [`lib/main.dart` / `lib/core/database/`]
- [x] [Review][Defer] Phase tint dark-mode convention (`phaseColor.withValues(alpha: 0.15)`) documented in comment but unenforced in code — deferred, will be addressed when phase UI widgets are built
- [x] [Review][Defer] `local_auth` declared in `pubspec.yaml` but unused in Story 1.3 — deferred, forward-declaration for Story 5.2 (App Lock)
- [x] [Review][Defer] `minSdk` hardcoded to 23 overrides `flutter.minSdkVersion` — deferred, intentional requirement for `flutter_secure_storage` (API 23+); already noted in Story 1.2
- [x] [Review][Defer] `isFdroid` not wired to fdroid productFlavor via `--dart-define` — deferred, already tracked from Stories 1.1 and 1.2

## Dev Notes

### PREREQUISITE: Font Files Must Be Downloaded Manually

The Nunito font is from Google Fonts but **must be bundled locally** (zero-network constraint — no `google_fonts` package). The dev agent cannot download binary files. Before running the app:

1. Go to `https://fonts.google.com/specimen/Nunito` → Download family
2. Unzip → navigate to `Nunito/static/`
3. Copy these 3 files to `assets/fonts/` (create the directory):
   - `Nunito-Regular.ttf`
   - `Nunito-SemiBold.ttf`
   - `Nunito-Bold.ttf`

**`pubspec.yaml` additions (exact YAML — indentation matters):**

```yaml
flutter:
  uses-material-design: true
  generate: true

  assets:
    - assets/fonts/

  fonts:
    - family: Nunito
      fonts:
        - asset: assets/fonts/Nunito-Regular.ttf
          weight: 400
        - asset: assets/fonts/Nunito-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Nunito-Bold.ttf
          weight: 700
```

### Complete Color Hex Table

```dart
abstract final class AppColors {
  // Primary
  static const Color primary              = Color(0xFF800080);
  static const Color primaryLight         = Color(0xFFCC80CC);
  static const Color primarySurfaceTint   = Color(0xFFF5EAF5);
  static const Color primaryDark          = Color(0xFF5C005C);
  // Secondary
  static const Color secondary            = Color(0xFFE8729A);
  static const Color secondaryLight       = Color(0xFFF5B8CE);
  static const Color secondarySurface     = Color(0xFFFDF0F5);
  // Phase colors
  static const Color phaseMenstruation    = Color(0xFFD4547A);
  static const Color phaseFollicular      = Color(0xFF7986CB);
  static const Color phaseOvulation       = Color(0xFFFF8A65);
  static const Color phaseLuteal          = Color(0xFFAB47BC);
  // Phase tints (light mode only; dark mode: phaseColor.withValues(alpha: 0.15))
  static const Color phaseMenstruationTint = Color(0xFFFDEDF2);
  static const Color phaseFollicularTint   = Color(0xFFEEF0FB);
  static const Color phaseOvulationTint    = Color(0xFFFFF0EB);
  static const Color phaseLutealTint       = Color(0xFFF8EBF9);
  // Neutrals
  static const Color neutral900           = Color(0xFF1A1225);
  static const Color neutral700           = Color(0xFF4A3D56);
  static const Color neutral500           = Color(0xFF7A6D85);
  static const Color neutral300           = Color(0xFFBDB4C6);
  static const Color neutral100           = Color(0xFFEDE8F2);
  static const Color neutral50            = Color(0xFFFAF7FC);
  // Semantic
  static const Color error                = Color(0xFFC62828);
  static const Color warning              = Color(0xFFE65100);
  static const Color success              = Color(0xFF2E7D32);
  static const Color irregularFlag        = Color(0xFFFF5722);
  // Dark mode surfaces
  static const Color darkBackground       = Color(0xFF0F0A14);
  static const Color darkSurface          = Color(0xFF1C1224);
  static const Color darkSurfaceElevated  = Color(0xFF271A33);
  static const Color darkSurfaceHighest   = Color(0xFF31224A);
}
```

### Pre-computed TextStyle Values

The `height` field = `line_height_px / font_size_px`. `letterSpacing` is in logical pixels (direct from DESIGN.md). `fontSize` is a `double`.

| Style | fontSize | fontWeight | height | letterSpacing |
|---|---|---|---|---|
| displayLarge | 57 | w400 | 1.123 | -0.25 |
| displayMedium | 45 | w400 | 1.156 | 0 |
| displaySmall | 36 | w400 | 1.222 | 0 |
| headlineLarge | 32 | w700 | 1.25 | 0 |
| headlineMedium | 28 | w700 | 1.286 | 0 |
| headlineSmall | 24 | w600 | 1.333 | 0 |
| titleLarge | 22 | w600 | 1.273 | 0 |
| titleMedium | 16 | w600 | 1.5 | 0.15 |
| titleSmall | 14 | w600 | 1.429 | 0.1 |
| bodyLarge | 16 | w400 | 1.5 | 0.5 |
| bodyMedium | 14 | w400 | 1.429 | 0.25 |
| bodySmall | 12 | w400 | 1.333 | 0.4 |
| labelLarge | 14 | w600 | 1.429 | 0.1 |
| labelMedium | 12 | w600 | 1.333 | 0.5 |
| labelSmall | 11 | w600 | 1.455 | 0.5 |

Note: DESIGN.md defines 15 type roles; the epics say "13" which is a miscounting error. Use all 15 — they map 1:1 to Material 3 `TextTheme` slots.

**`AppTextStyles` skeleton:**

```dart
abstract final class AppTextStyles {
  static const String _family = 'Nunito';

  static const TextStyle displayLarge = TextStyle(
    fontFamily: _family, fontSize: 57, fontWeight: FontWeight.w400,
    height: 1.123, letterSpacing: -0.25,
  );
  // ... all 15 styles

  static TextTheme get textTheme => TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}
```

### ColorScheme Reference

**Light ColorScheme (construct via `ColorScheme(brightness: Brightness.light, ...)`):**

```dart
const ColorScheme(
  brightness: Brightness.light,
  primary: AppColors.primary,                   // #800080
  onPrimary: Colors.white,
  primaryContainer: AppColors.primarySurfaceTint, // #F5EAF5
  onPrimaryContainer: AppColors.primaryDark,
  secondary: AppColors.secondary,               // #E8729A
  onSecondary: Colors.white,
  secondaryContainer: AppColors.secondarySurface,
  onSecondaryContainer: AppColors.neutral900,
  surface: AppColors.neutral50,                 // #FAF7FC (cards, sheets)
  onSurface: AppColors.neutral900,
  onSurfaceVariant: AppColors.neutral700,
  error: AppColors.error,                       // #C62828
  onError: Colors.white,
  outline: AppColors.neutral300,
  outlineVariant: AppColors.neutral100,
)
```

**Dark ColorScheme:**

```dart
const ColorScheme(
  brightness: Brightness.dark,
  primary: AppColors.primaryLight,              // #CC80CC
  onPrimary: AppColors.darkBackground,
  primaryContainer: AppColors.primaryDark,
  onPrimaryContainer: AppColors.primaryLight,
  secondary: AppColors.secondary,               // #E8729A
  onSecondary: AppColors.darkBackground,
  secondaryContainer: AppColors.neutral700,
  onSecondaryContainer: AppColors.neutral100,
  surface: AppColors.darkSurface,               // #1C1224 (cards, sheets)
  onSurface: AppColors.neutral100,
  onSurfaceVariant: AppColors.neutral300,
  error: AppColors.error,
  onError: Colors.white,
  outline: AppColors.neutral500,
  outlineVariant: AppColors.neutral700,
)
```

**Dark ThemeData extras (set directly on ThemeData, not ColorScheme):**

```dart
ThemeData(
  colorScheme: darkColorScheme,
  scaffoldBackgroundColor: AppColors.darkBackground,  // #0F0A14
  textTheme: AppTextStyles.textTheme,
  useMaterial3: true,
  // shape themes below
)
```

### AppSpacing and AppRadius

```dart
abstract final class AppSpacing {
  static const double baseUnit                 = 8;
  static const double screenHorizontalPadding  = 20;
  static const double sectionGap               = 24;
  static const double componentGap             = 12;
  static const double denseGap                 = 8;
  static const double cardInternalPadding      = 16;
  static const double sheetInternalPadding     = 20;
}

abstract final class AppRadius {
  static const double xs   = 4;
  static const double sm   = 8;
  static const double md   = 12;
  static const double lg   = 16;
  static const double xl   = 24;
  static const double pill = 9999;
}
```

### Shape Themes in ThemeData

Apply the radius tokens to Material 3 widget themes. Both light and dark share these:

```dart
cardTheme: const CardTheme(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
  ),
  clipBehavior: Clip.antiAlias,
),
bottomSheetTheme: const BottomSheetThemeData(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
  ),
  clipBehavior: Clip.antiAlias,
),
chipTheme: const ChipThemeData(
  shape: StadiumBorder(), // pill shape
),
filledButtonTheme: FilledButtonThemeData(
  style: FilledButton.styleFrom(
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
    ),
  ),
),
```

### app.dart Structure

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // keep if needed, or remove
import 'core/l10n/app_localizations.dart';
import 'core/theme/app_theme.dart';

class PeriodTrackerApp extends StatelessWidget {
  const PeriodTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Period Tracker',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(
        body: Center(child: Text('Period Tracker Foundation')),
      ),
    );
  }
}
```

### main.dart Changes

**Current state:** `MyApp` class in `main.dart` with stub `MaterialApp`. Replace with `PeriodTrackerApp` from `app.dart`.

**What to change:**
1. Add `import 'app.dart';`
2. Replace `child: const MyApp()` → `child: const PeriodTrackerApp()`
3. Remove `class MyApp extends StatelessWidget { ... }` entirely
4. Remove `import 'package:flutter/material.dart'` from `main.dart` if only used by `MyApp` (leave it if used elsewhere; double-check before removing)

**Must NOT change:**
- `const bool isFdroid = bool.fromEnvironment('FDROID_BUILD');` at top — keep intact
- `EncryptionService.init()` and `AppDatabase.open()` logic — untouched
- `AppLifecycleListener` and `_lifecycleListener` — untouched
- `ProviderScope` override of `appDatabaseProvider` — untouched
- `catch (DatabaseException)` handler — untouched

### Architecture Compliance

- `core/theme/` files import only `package:flutter/material.dart` — no Drift, no Riverpod, no feature packages
- `AppColors`, `AppTextStyles`, `AppTheme`, `AppSpacing`, `AppRadius` are all `abstract final` (non-instantiable utility classes)
- No `index.dart` barrel files in `core/theme/`
- Each file exports one primary class
- `app.dart` may import `flutter_riverpod` if needed downstream, but Story 1.3 does not require any Riverpod providers — `PeriodTrackerApp` is a pure `StatelessWidget`

### File Locations Summary

**Files to CREATE:**
- `assets/fonts/Nunito-Regular.ttf` ← download manually
- `assets/fonts/Nunito-SemiBold.ttf` ← download manually
- `assets/fonts/Nunito-Bold.ttf` ← download manually
- `lib/core/theme/app_colors.dart`
- `lib/core/theme/app_text_styles.dart`
- `lib/core/theme/app_theme.dart` (contains `AppTheme`, `AppSpacing`, `AppRadius`)
- `lib/app.dart`
- `test/core/theme/app_theme_test.dart`

**Files to UPDATE:**
- `lib/main.dart` — replace `MyApp` with `PeriodTrackerApp`
- `pubspec.yaml` — add `assets:` section and `fonts:` section

**Files NOT to touch:**
- `lib/core/database/` — no changes
- `lib/core/security/` — no changes
- `lib/core/l10n/` — l10n already set up; `AppLocalizations` generated and ready to use
- `lib/core/utils/` — no changes
- `test/core/database/` — no changes
- `test/widget_test.dart` — no changes (smoke test uses `ProviderScope` + `PeriodTrackerApp` — update `MyApp` reference here too!)

> **REGRESSION RISK:** `test/widget_test.dart` references `MyApp` — update it to `PeriodTrackerApp` after removing `MyApp` from `main.dart`, or the test will fail to compile.

### Previous Story Intelligence (Story 1.2 Learnings)

- `drift_dev` is pinned to `^2.31.0` (pubspec.yaml comment explains why) — do NOT upgrade
- `lib/main.dart` already has `isFdroid` constant — do NOT remove
- `lib/core/l10n/` already has generated `app_localizations.dart` — import via `'core/l10n/app_localizations.dart'`
- `AppLifecycleListener` stored in top-level `_lifecycleListener` — already in place, do NOT remove
- `avoid_print` lint is enforced — no debug print statements
- No barrel files anywhere

### References

- [Source: _bmad-output/planning-artifacts/epics.md#Story 1.3]
- [Source: _bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/DESIGN.md#Colors]
- [Source: _bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/DESIGN.md#Typography]
- [Source: _bmad-output/planning-artifacts/architecture.md#Project Structure & Boundaries (core/theme/)]
- [Source: _bmad-output/planning-artifacts/architecture.md#Frontend Architecture]
- [Source: _bmad-output/project-context.md#Technology Stack & Versions]
- [Source: _bmad-output/project-context.md#Critical Don't-Miss Rules]

## Dev Agent Record

### Agent Model Used

claude-sonnet-4-6

### Debug Log References

- Fixed `CardTheme` → `CardThemeData` (Flutter 3.44 API change)
- Fixed pre-existing `AppExitResponse` undefined: added `import 'dart:ui' show AppExitResponse;` — symbol lives in `dart:ui`, not in `package:flutter/services.dart`
- Updated `test/widget_test.dart` to reference `PeriodTrackerApp` (regression risk noted in Dev Notes)

### Completion Notes List

- All 30 AppColors tokens defined as `static const Color` in `abstract final class AppColors`
- 15 AppTextStyles defined with Nunito font, exact font sizes/weights/heights from DESIGN.md; `TextTheme get textTheme` maps all 15 to Material 3 slots
- `AppTheme.light()` and `AppTheme.dark()` with `useMaterial3: true`, correct ColorSchemes, Nunito text theme, shape themes (cardTheme lg=16, bottomSheetTheme xl=24 top, chipTheme pill, filledButtonTheme md=12)
- `AppSpacing` (7 constants) and `AppRadius` (6 constants) defined in `app_theme.dart`
- `lib/app.dart` created with `PeriodTrackerApp`, localization delegates, system theme mode
- `lib/main.dart` updated: `MyApp` removed, `PeriodTrackerApp` referenced, `isFdroid` preserved
- `pubspec.yaml` updated with `assets/fonts/` glob and Nunito font declaration (Regular/400, SemiBold/600, Bold/700)
- 19/19 tests pass (16 new theme tests + 3 pre-existing database/smoke tests); `flutter analyze` zero errors

### File List

- `lib/core/theme/app_colors.dart` (created)
- `lib/core/theme/app_text_styles.dart` (created)
- `lib/core/theme/app_theme.dart` (created)
- `lib/app.dart` (created)
- `test/core/theme/app_theme_test.dart` (created)
- `lib/main.dart` (updated)
- `pubspec.yaml` (updated)
- `pubspec.lock` (updated)
- `test/widget_test.dart` (updated)

## Change Log

- 2026-06-11: Story 1.3 implemented — Core Design System (AppColors, AppTextStyles, AppTheme, AppSpacing, AppRadius, app.dart, main.dart update, pubspec.yaml fonts/assets). 19/19 tests pass.
