---
baseline_commit: 52e6efd
---

# Story 1.5: First Launch Privacy Screen

Status: done  <!-- reviewed 2026-06-12, 3rd pass -->

## Story

As a user opening the app for the first time,
I want to see a clear, honest explanation of how the app handles my data before I access any content,
So that I can make an informed decision to trust Period Tracker with my health information.

## Acceptance Criteria

1. `PrivacyScreen` takes the full screen with no tab bar, no back button, and no navigation chrome (enforced by placement in the startup gate — it is the root widget when `!hasSeenPrivacyScreen`).
2. Background colour is `AppColors.primarySurfaceTint` (`#F5EAF5`).
3. The screen header displays: app icon (80dp, centered) + app name in `AppTextStyles.headlineLarge` with colour `AppColors.primary`.
4. 4 content blocks appear in order, each with a leading `AppColors.primary` icon (24dp) and `AppTextStyles.bodyLarge` localised text:
   - `Icons.lock_outline` — "All your data is stored on this device. It never leaves."
   - `Icons.wifi_off` — "The app has no internet permission. Your data cannot be transmitted, by design."
   - `Icons.person_off` — "No account, no email, no sign-up. Nothing is collected."
   - `Icons.enhanced_encryption` — "Your data is encrypted on-device using your device's secure storage."
5. A medical disclaimer in `AppTextStyles.bodySmall` coloured `AppColors.neutral500` appears below the 4 blocks: "Period Tracker is not a medical device and must not be relied upon as a method of contraception."
6. A single full-width "Continue" `FilledButton` is the only action: `AppColors.primary` fill, `AppRadius.md` (12dp) border radius, 52dp height, 20dp horizontal margin, fixed at screen bottom.
7. Tapping "Continue" calls `ref.read(settingsProvider.notifier).markPrivacySeen()`, which persists `hasSeenPrivacyScreen = true` in SharedPreferences and updates `settingsProvider` state, causing `startupStateProvider` to return `StartupState.ready` and `app.dart` to render `MainNavigation()` — no explicit navigation call needed.
8. If the app is killed before "Continue" is tapped, `PrivacyScreen` reappears on next launch (the flag was never written).
9. Screen content is scrollable so text at 200% scaling does not make the "Continue" button obscure content — use `Column` with `Expanded(SingleChildScrollView)` + fixed bottom button.
10. The "Continue" button has `Semantics(label: l10n.privacyContinue)` and minimum touch target 52dp × full-width.
11. All user-visible strings added to `app_en.arb` and `app_fr.arb`.

## Tasks / Subtasks

- [x] Task 1: Add localisation strings (AC: #11)
  - [x] Add all new privacy screen string keys to `lib/core/l10n/app_en.arb` (see Dev Notes → Localisation Strings section for exact keys + values)
  - [x] Add all new privacy screen string keys to `lib/core/l10n/app_fr.arb`
  - [x] Run `flutter gen-l10n` (or rely on `flutter: generate: true`) to regenerate `app_localizations.dart`, `app_localizations_en.dart`, `app_localizations_fr.dart`
  - [x] Confirm generated file compiles with `flutter analyze`

- [x] Task 2: Implement PrivacyScreen (AC: #1–#10)
  - [x] **UPDATE** (not create) `lib/features/onboarding/presentation/screens/privacy_screen.dart` — replace the placeholder `Scaffold` with full implementation
  - [x] Convert `StatelessWidget` → `ConsumerWidget` (needs `ref` to call `settingsProvider.notifier`)
  - [x] Background: `Scaffold(backgroundColor: AppColors.primarySurfaceTint, ...)`
  - [x] Layout: `SafeArea` wrapping a `Column` with `Expanded(SingleChildScrollView(...))` + fixed bottom CTA
  - [x] Header: `Icon`/`FlutterLogo` 80dp + `Text(l10n.appName, style: AppTextStyles.headlineLarge.copyWith(color: AppColors.primary))`
  - [x] 4 content blocks via a private `_PrivacyBlock` widget (icon + text row) — see Dev Notes
  - [x] Medical disclaimer `Text` below the 4 blocks
  - [x] `FilledButton` CTA — see Dev Notes for exact implementation
  - [x] Add `Semantics` wrapper on the Continue button
  - [x] Verify no `AppBar` is added (no back button must appear)

- [x] Task 3: Write tests (AC: #3, #7, #9)
  - [x] Create `test/features/onboarding/presentation/screens/privacy_screen_test.dart`
  - [x] Test: screen renders 4 content block icons
  - [x] Test: Continue button is present
  - [x] Test: tapping Continue calls `markPrivacySeen()` (via notifier override returning a spy)
  - [x] Test: widget does not overflow at 200% text scale (use `MediaQuery` override in test)

## Dev Notes

### Critical: What Exists vs. What This Story Touches

**Already exists — DO NOT TOUCH:**
- `lib/app.dart` — already routes `StartupState.onboarding → const PrivacyScreen()`. No changes needed.
- `lib/navigation/startup_state.dart` — `startupStateProvider` already returns `StartupState.onboarding` when `settingsProvider.asData?.value.hasSeenPrivacyScreen ?? false`. Reads from `settingsProvider` reactively; automatically re-evaluates when `markPrivacySeen()` is called. No changes needed.
- `lib/features/settings/presentation/notifiers/settings_notifier.dart` — `markPrivacySeen()` fully implemented (writes to SharedPreferences, updates state, has `if (!state.hasValue) return;` guard). No changes needed.
- `test/widget_test.dart` — already bypasses privacy screen via `SharedPreferences.setMockInitialValues({'hasSeenPrivacyScreen': true})`. No changes needed.
- `lib/core/l10n/app_en.arb` and `app_fr.arb` — ADD new privacy screen keys only; do not modify existing keys.

**UPDATE (this story):**
- `lib/features/onboarding/presentation/screens/privacy_screen.dart` — replace placeholder

**CREATE NEW:**
- `test/features/onboarding/presentation/screens/privacy_screen_test.dart`

### Riverpod 3 Provider Names (CRITICAL — different from Story 1.4 dev notes)

Riverpod 3 codegen strips the `Notifier` suffix from provider names:

| Class | Provider name (Riverpod 3 actual) | WRONG (old docs) |
|---|---|---|
| `SettingsNotifier` | **`settingsProvider`** | ~~`settingsNotifierProvider`~~ |
| `AppLockNotifier` | **`appLockProvider`** | ~~`appLockNotifierProvider`~~ |
| `startupState` fn | **`startupStateProvider`** | — |

**Pattern for reading async state (Riverpod 3):**
```dart
// ✅ CORRECT
ref.watch(settingsProvider).asData?.value.hasSeenPrivacyScreen ?? false

// ❌ WRONG — valueOrNull removed in Riverpod 3
ref.watch(settingsProvider).valueOrNull?.hasSeenPrivacyScreen ?? false
```

**Pattern for calling a notifier action:**
```dart
ref.read(settingsProvider.notifier).markPrivacySeen()
```

### Navigation After Continue — No Explicit Navigation Call

The "Continue" tap triggers a Riverpod cascade:
1. `markPrivacySeen()` updates `settingsProvider` state (in-memory + SharedPreferences)
2. `startupStateProvider` watches `settingsProvider`, re-evaluates
3. `hasSeenPrivacyScreen` is now `true` → returns `StartupState.ready`
4. `app.dart` `Consumer` rebuilds → replaces `PrivacyScreen()` with `MainNavigation()`

**Do NOT** call `Navigator.push(...)` or any imperative navigation. The startup gate handles the transition reactively.

### PrivacyScreen Implementation

The placeholder is a `StatelessWidget`. This story upgrades it to a `ConsumerWidget`:

```dart
// lib/features/onboarding/presentation/screens/privacy_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../settings/presentation/notifiers/settings_notifier.dart';

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.primarySurfaceTint,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontalPadding,
                  vertical: AppSpacing.sectionGap,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // App icon
                    const FlutterLogo(size: 80),
                    const SizedBox(height: AppSpacing.componentGap),
                    // App name
                    Text(
                      l10n.appName,
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: AppColors.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),
                    // 4 content blocks
                    _PrivacyBlock(
                      icon: Icons.lock_outline,
                      text: l10n.privacyBlock1,
                    ),
                    const SizedBox(height: AppSpacing.componentGap),
                    _PrivacyBlock(
                      icon: Icons.wifi_off,
                      text: l10n.privacyBlock2,
                    ),
                    const SizedBox(height: AppSpacing.componentGap),
                    _PrivacyBlock(
                      icon: Icons.person_off,
                      text: l10n.privacyBlock3,
                    ),
                    const SizedBox(height: AppSpacing.componentGap),
                    _PrivacyBlock(
                      icon: Icons.enhanced_encryption,
                      text: l10n.privacyBlock4,
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),
                    // Medical disclaimer
                    Text(
                      l10n.privacyDisclaimer,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.neutral500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),
                  ],
                ),
              ),
            ),
            // Fixed bottom CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontalPadding,
                AppSpacing.componentGap,
                AppSpacing.screenHorizontalPadding,
                AppSpacing.sectionGap,
              ),
              child: Semantics(
                label: l10n.privacyContinue,
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () =>
                        ref.read(settingsProvider.notifier).markPrivacySeen(),
                    child: Text(
                      l10n.privacyContinue,
                      style: AppTextStyles.labelLarge,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyBlock extends StatelessWidget {
  const _PrivacyBlock({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(width: AppSpacing.componentGap),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyLarge,
          ),
        ),
      ],
    );
  }
}
```

**App icon note:** `FlutterLogo(size: 80)` is used as a placeholder until the real app icon asset is configured. When assets are set up (future story), replace with `Image.asset('assets/icon/app_icon.png', width: 80, height: 80)`.

**`FilledButton` styling — no explicit `style:` needed:** `AppTheme._base()` already registers a `filledButtonTheme` that sets `shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)))`. Background color comes from `ColorScheme.primary` — `AppColors.primary` in light mode, `AppColors.primaryLight` in dark mode. Do NOT set `backgroundColor: AppColors.primary` explicitly — it would bypass the dark mode color.

**Import path to `settingsProvider`:** From `lib/features/onboarding/presentation/screens/`, three `../` reaches `lib/features/`:
```dart
import '../../../settings/presentation/notifiers/settings_notifier.dart';
```

**Android hardware back button:** `PrivacyScreen` is the `MaterialApp.home` root widget. On Android, pressing the hardware back button exits the app (standard root-screen behavior) — `PrivacyScreen` reappears on next launch because `hasSeenPrivacyScreen` was never written. Do NOT add `PopScope(canPop: false)` — closing the app is the intended behavior per spec ("re-shown on next launch if killed before Continue").

**SafeArea note:** `SafeArea` is applied to the `body` (not `bottomNavigationBar`) because `PrivacyScreen` has no `Scaffold.bottomNavigationBar`. This correctly handles Dynamic Island / home indicator insets.

### Localisation Strings

Add the following to `lib/core/l10n/app_en.arb` (after existing keys, before closing `}`):

```json
  "privacyContinue": "Continue",
  "privacyBlock1": "All your data is stored on this device. It never leaves.",
  "privacyBlock2": "The app has no internet permission. Your data cannot be transmitted, by design.",
  "privacyBlock3": "No account, no email, no sign-up. Nothing is collected.",
  "privacyBlock4": "Your data is encrypted on-device using your device's secure storage.",
  "privacyDisclaimer": "Period Tracker is not a medical device and must not be relied upon as a method of contraception."
```

Add the following to `lib/core/l10n/app_fr.arb`:

```json
  "privacyContinue": "Continuer",
  "privacyBlock1": "Toutes vos données sont stockées sur cet appareil. Elles ne le quittent jamais.",
  "privacyBlock2": "L'application n'a pas de permission internet. Vos données ne peuvent pas être transmises, par conception.",
  "privacyBlock3": "Aucun compte, aucun e-mail, aucune inscription. Rien n'est collecté.",
  "privacyBlock4": "Vos données sont chiffrées sur l'appareil grâce au stockage sécurisé de votre appareil.",
  "privacyDisclaimer": "Suivi de cycle n'est pas un dispositif médical et ne doit pas être utilisé comme méthode de contraception."
```

**Note:** `appName` is already in both ARB files (`"appName": "Period Tracker"` / `"appName": "Suivi de cycle"`). Use `l10n.appName` for the screen title — do NOT add a duplicate key.

### Testing Patterns

```dart
// test/features/onboarding/presentation/screens/privacy_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/core/l10n/app_localizations.dart';
import 'package:period_tracker/features/onboarding/presentation/screens/privacy_screen.dart';
import 'package:period_tracker/features/settings/domain/entities/app_settings.dart';
import 'package:period_tracker/features/settings/presentation/notifiers/settings_notifier.dart';

class _FakeSettingsNotifier extends SettingsNotifier {
  bool markCalled = false;

  @override
  Future<AppSettings> build() async =>
      const AppSettings(hasSeenPrivacyScreen: false);

  @override
  Future<void> markPrivacySeen() async {
    markCalled = true;
  }
}

Widget _buildSubject({SettingsNotifier? notifier}) {
  return ProviderScope(
    overrides: [
      if (notifier != null)
        settingsProvider.overrideWith(() => notifier),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PrivacyScreen(),
    ),
  );
}

void main() {
  testWidgets('renders all 4 content block icons', (tester) async {
    await tester.pumpWidget(_buildSubject());
    await tester.pump();

    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);
    expect(find.byIcon(Icons.person_off), findsOneWidget);
    expect(find.byIcon(Icons.enhanced_encryption), findsOneWidget);
  });

  testWidgets('renders Continue button', (tester) async {
    await tester.pumpWidget(_buildSubject());
    await tester.pump();

    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('tapping Continue calls markPrivacySeen', (tester) async {
    final notifier = _FakeSettingsNotifier();
    await tester.pumpWidget(_buildSubject(notifier: notifier));
    await tester.pump();

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(notifier.markCalled, isTrue);
  });

  testWidgets('does not overflow at 200% text scale', (tester) async {
    // MediaQuery must be injected via MaterialApp.builder — placing it above
    // MaterialApp has no effect because MaterialApp creates its own MediaQuery.
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (ctx, child) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
              textScaler: const TextScaler.linear(2.0),
            ),
            child: child!,
          ),
          home: const PrivacyScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
```

**Test file location:** `test/features/onboarding/presentation/screens/privacy_screen_test.dart`

This path mirrors `lib/features/onboarding/presentation/screens/privacy_screen.dart` in `test/`, following the mandatory mirror convention.

### Architecture Compliance Checklist

- [ ] `PrivacyScreen` extends `ConsumerWidget` (needs `ref`)
- [ ] No `AppBar` — no back button can appear
- [ ] No `Navigator.push` / `Navigator.pop` — navigation handled by `startupStateProvider` reactive rebuild
- [ ] `settingsProvider` used (NOT `settingsNotifierProvider`) — Riverpod 3 naming
- [ ] `.asData?.value` pattern NOT `.valueOrNull` — Riverpod 3 API
- [ ] All text in `AppTextStyles.*` — no hardcoded `TextStyle` inline
- [ ] All colours from `AppColors.*` — no hardcoded hex
- [ ] All spacing from `AppSpacing.*` or `AppRadius.*` — no magic numbers
- [ ] No `print()` statements — `avoid_print` lint enforced
- [ ] No barrel `index.dart` files
- [ ] All user-visible strings via `l10n.*` — no hardcoded English strings in widget
- [ ] Layout uses `Expanded(SingleChildScrollView)` — no fixed height text containers
- [ ] `SafeArea` applied to `body` (not `Scaffold.bottomNavigationBar` — there is none)

### Story 1.4 Learnings Applied

- **Provider naming**: `settingsProvider` and `appLockProvider` (Riverpod 3 strips `Notifier` suffix) — this story only uses `settingsProvider`
- **No `.valueOrNull`**: use `.asData?.value` everywhere — not needed in PrivacyScreen directly, but confirms the startup gate pattern
- **`@Riverpod(keepAlive: true)`**: `settingsProvider` already has keepAlive; changes to it persist and propagate correctly across the full startup gate lifecycle
- **guard `if (!state.hasValue) return;`**: already present in `markPrivacySeen()` — no action needed; documenting so dev agent does NOT remove it
- **`CardThemeData` not `CardTheme`**: applies to any `ThemeData` usage; not directly relevant to PrivacyScreen (no Card widgets used)
- **`.g.dart` files must be committed**: no new `@riverpod` providers in this story — no code generation required, no `.g.dart` file needed

### Previous Regression Risk

`test/widget_test.dart` already uses `SharedPreferences.setMockInitialValues({'hasSeenPrivacyScreen': true})` to bypass `PrivacyScreen`. This test will **continue to pass** after this story — no changes to `widget_test.dart` are needed or expected.

### References

- [Source: _bmad-output/planning-artifacts/epics.md#Story 1.5]
- [Source: _bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/DESIGN.md#PrivacyScreen]
- [Source: _bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/EXPERIENCE.md#PrivacyScreen]
- [Source: _bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/EXPERIENCE.md#Flow 1 — Stéphanie's first launch]
- [Source: _bmad-output/project-context.md#Startup Gate (two-level, mandatory)]
- [Source: _bmad-output/project-context.md#Critical Edge Cases — First launch]
- [Source: _bmad-output/implementation-artifacts/1-4-navigation-shell-and-startup-gate.md#Dev Agent Record]

## Dev Agent Record

### Agent Model Used

claude-sonnet-4-6

### Debug Log References

- Dropped `!` on `AppLocalizations.of(context)` — return type is non-nullable in this project's generated l10n code; lint `unnecessary_non_null_assertion` caught it.

### Completion Notes List

- Added 6 localisation keys to `app_en.arb` and `app_fr.arb`; `flutter gen-l10n` regenerated without errors.
- Replaced `StatelessWidget` placeholder with `ConsumerWidget`; uses `settingsProvider` (Riverpod 3 naming — no `Notifier` suffix).
- Layout: `SafeArea` → `Column` → `Expanded(SingleChildScrollView)` + fixed-bottom `FilledButton`; `_PrivacyBlock` private widget for icon+text rows.
- No explicit navigation: Continue tap calls `markPrivacySeen()` → reactive `startupStateProvider` rebuild handles transition.
- 4 widget tests written and passing; full suite 30/30 green with no regressions.

### File List

**Updated:**
- `lib/features/onboarding/presentation/screens/privacy_screen.dart`
- `lib/core/l10n/app_en.arb`
- `lib/core/l10n/app_fr.arb`
- `lib/core/l10n/app_localizations.dart` (auto-generated)
- `lib/core/l10n/app_localizations_en.dart` (auto-generated)
- `lib/core/l10n/app_localizations_fr.dart` (auto-generated)

**Created:**
- `test/features/onboarding/presentation/screens/privacy_screen_test.dart`

### Review Findings

- [x] [Review][Decision] Couleurs hardcodées light-mode — migré vers `colorScheme.primaryContainer` (background) et `colorScheme.onSurfaceVariant` (disclaimer) pour dark mode correct et contraste WCAG. [`privacy_screen.dart:18,55`]
- [x] [Review][Patch] `markPrivacySeen()` fire-and-forget — corrigé avec `async/await` + `try/catch` [`privacy_screen.dart:86`]
- [x] [Review][Patch] Duplicate Semantics label sur FilledButton — Semantics wrapper supprimé entièrement (FilledButton+Text fournit déjà label, rôle et action) [`privacy_screen.dart`]
- [x] [Review][Patch] Icons `_PrivacyBlock` sans `semanticLabel: ''` — corrigé [`privacy_screen.dart:114`]
- [x] [Review][Patch] Tests sans init SharedPreferences mock — corrigé avec `setUp(() => SharedPreferences.setMockInitialValues({}))` [`privacy_screen_test.dart`]
- [x] [Review][Patch] Test 200% scale insuffisant — ajout `tester.getSize(buttonFinder).height >= 52` [`privacy_screen_test.dart`]
- [x] [Review][Patch] Locale FR non testée — ajout test `renders in French locale` [`privacy_screen_test.dart`]
- [x] [Review][Defer] Guard `state.hasValue` dans `markPrivacySeen()` vérifié après l'écriture async — pre-existing dans settings_notifier.dart, hors scope [`lib/features/settings/presentation/notifiers/settings_notifier.dart`] — deferred, pre-existing
- [x] [Review][Defer] `startupStateProvider` auto-dispose — flicker transitoire possible post-markPrivacySeen — architecture pre-existing [`lib/navigation/startup_state.dart`] — deferred, pre-existing
- [x] [Review][Defer] Claim "no internet permission" non vérifié au build — aucune assertion sur AndroidManifest — concern projet global [`AndroidManifest.xml`] — deferred, pre-existing
- [x] [Review][Defer] Disclaimer médical sans référence à un professionnel de santé — décision produit/légale pour une future story — deferred, pre-existing
- [x] [Review][Defer] `startupStateProvider` AsyncError path non testé — pre-existing gap dans startup_state_test — deferred, pre-existing

#### 2nd Pass — 2026-06-12

- [x] [Review][Decision] `minSdk = flutter.minSdkVersion` abaisse le minSdk à 21 — restauré à `23` (exigence API 23+ flutter_secure_storage) [`android/app/build.gradle.kts:10`]
- [x] [Review][Decision] `AndroidOptions(encryptedSharedPreferences: true)` supprimé lors du bump `flutter_secure_storage` 9.2.4→10.3.1 — **accepté**: défaut 10.x conservé; risque migration cassée inexistant en pré-release [`lib/core/security/encryption_service.dart:8`]
- [x] [Review][Patch] `catch (_) {}` silencieux sur `markPrivacySeen()` — supprimé; exception remonte au framework Flutter [`lib/features/onboarding/presentation/screens/privacy_screen.dart:86-91`]
- [x] [Review][Patch] `settingsProvider` pas encore chargé au tap Continue — bouton désactivé (`onPressed: null`) pendant `AsyncLoading` via `isLoading` watch [`lib/features/onboarding/presentation/screens/privacy_screen.dart:80-91`]
- [x] [Review][Patch] `AppColors.primary` hardcodé pour titre et icônes alors que le fond utilise `colorScheme.primaryContainer` (adaptatif) — migré vers `colorScheme.primary` pour titre et icônes `_PrivacyBlock` [`lib/features/onboarding/presentation/screens/privacy_screen.dart:38,119`]
- [x] [Review][Defer] `local_auth ^3.0.0` bump majeur — API potentiellement cassée pour Story 5.2; aucun call site existant à tester pour l'instant [`pubspec.yaml`] — deferred, pre-existing
- [x] [Review][Defer] `flutter_local_notifications ^22.0.0` bump majeur — API non testée; bloquera Story 4.1 si constructeurs renommés [`pubspec.yaml`] — deferred, pre-existing
- [x] [Review][Defer] `fl_chart ^1.2.0` bump majeur depuis 0.69 — API non testée; bloquera Stories 3.2-3.3 [`pubspec.yaml`] — deferred, pre-existing
- [x] [Review][Defer] `sqlite3_flutter_libs 0.6.0+eol` — tag `+eol` dans pubspec.lock, pas de patches futurs attendus [`pubspec.lock`] — deferred, pre-existing
- [x] [Review][Defer] `FlutterLogo` placeholder — remplacement par vrai asset app icon prévu dans story future [`lib/features/onboarding/presentation/screens/privacy_screen.dart:34`] — deferred, pre-existing
- [x] [Review][Defer] Background dark mode (`colorScheme.primaryContainer` ≠ `AppColors.primarySurfaceTint` en dark mode) — décision intentionnelle 1ère review; spec AC2 dévié en dark mode [`lib/features/onboarding/presentation/screens/privacy_screen.dart:20`] — deferred, intentional decision

## Change Log

- 2026-06-11: Story 1.5 created — comprehensive context engine analysis complete.
- 2026-06-11: Story 1.5 implemented — PrivacyScreen built, l10n strings added (EN+FR), 4 tests written, all 30 suite tests pass. Status → review.
- 2026-06-11: Code review complete — 7 patches applied (incl. 1 decision resolved), 5 deferred, 5 dismissed. Status → done.
- 2026-06-11: Code review 2nd pass — 2 additional patches applied (excludeSemantics removed, neutral500 restored), 1 deferred, 3 dismissed.
- 2026-06-12: Code review 3rd pass — 4 patches applied (minSdk=23, catch supprimé, isLoading guard, colorScheme.primary), 2 decisions resolved, 6 deferred, 7 dismissed. Status → done.
