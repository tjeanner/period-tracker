# Deferred Work

## Deferred from: code review of 1-1-project-setup-and-build-configuration (2026-06-11)

- **CI: flutter-action@v2 not pinned to SHA** — supply chain best practice; third-party CI actions should be pinned to a full commit SHA (SLSA level 2+). Low urgency, address during CI hardening story.
- **CI: Xcode version not pinned on macos-latest** — macOS GitHub runners update Xcode without warning; a future image update may break iOS build non-deterministically. Pin via `xcode-version` in the flutter-action step or select a specific macOS runner.
- **isFdroid constant not wired to fdroid flavor via --dart-define** — `flutter build apk --flavor fdroid` does not automatically pass `--dart-define=FDROID_BUILD=true`; `isFdroid` will always be false in fdroid builds until the build command or a Gradle task explicitly passes the define. Address when fdroid flavor is first used in production.
- **custom_lint plugin server may hang in CI** — if the custom_lint analyzer plugin server fails to start, `flutter analyze` may hang indefinitely with no timeout; add a `timeout-minutes` to the analyze CI step.
- **CI only validates standard flavor APK** — the fdroid flavor APK is never built in CI; a compile error specific to the fdroid code path would pass CI undetected. Add `flutter build apk --flavor fdroid --dart-define=FDROID_BUILD=true` step when fdroid is actively used.

## Deferred from: code review of 1-1-project-setup-and-build-configuration Round 2 (2026-06-11)

- **F-05: isFdroid not wired via --dart-define in fdroid flavor** — `flutter build apk --flavor fdroid` without `--dart-define=FDROID_BUILD=true` means `isFdroid` is always `false` in fdroid builds. Wire via Fastlane lane or explicit Gradle task in release pipeline story.
- **F-07: subosito/flutter-action@v2 not pinned to SHA** — supply chain risk, pre-existing. Pin to full commit SHA for SLSA level 2 compliance during CI hardening.
- **F-09: CI does not validate fdroid flavor APK** — compile errors specific to fdroid code path will not be caught. Defer to when fdroid flavor is actively used in production.
- **F-10: Xcode version not pinned on macos-latest** — macOS runner image updates silently change Xcode version; non-deterministic iOS build breakage. Pin via `xcode-version` in flutter-action or select specific macOS runner version during CI hardening.
- **F-11: AppLocalizations.of(context)! null-assertion** — generated code uses `!` operator; crash if l10n delegate not registered. Addressed when MaterialApp is wired in Story 1.3/1.4.
- **F-12: No locale region fallback in lookupAppLocalizations** — `fr_CA`, `en_US` etc. not handled; fallback throws FlutterError. Flutter gen-l10n default behaviour; address if region-specific locales are added.

## Deferred from: code review of 1-3-core-design-system (2026-06-11)

- **`app_theme.dart` groups AppSpacing, AppRadius, AppTheme in one file** — spec-authorized exception to one-class-per-file rule; the three classes are functionally coupled (all used in `_base()`). Accepted intentionally. No action needed unless the rule is strictly re-evaluated in a future architecture review.
- **Wrong-key scenario on Android backup restore** — If the Android keychain is cleared (e.g. factory reset without full wipe, or app reinstall without backup exclusion) while the DB file survives, the first Drift query will throw an unhandled `DriftWrappedException` / `SQLITE_NOTADB`. No recovery path exists from the repository layer yet. Address in Story 5.2 (App Lock) or a dedicated recovery story.
- **Phase tint dark-mode convention unenforced** — `AppColors` phase tint tokens are light-mode values; dark mode should use `phaseColor.withValues(alpha: 0.15)` on `AppColors.darkSurface`. Convention is documented in a comment but no `ThemeExtension` or helper enforces it. Will surface as inconsistency when phase UI widgets are built in Epic 2.
- **local_auth declared but unused** — `local_auth: ^2.0.0` is in `pubspec.yaml` but no biometric gate is implemented in Story 1.3. Forward-declaration for Story 5.2 (App Lock). Android manifest entries (`USE_BIOMETRIC`, `USE_FINGERPRINT`) are injected at merge time regardless of usage.
- **minSdk hardcoded to 23 overrides flutter.minSdkVersion** — Intentional requirement for `flutter_secure_storage` (API 23+) and `local_auth`. Bypasses Flutter toolchain's own floor; if the Flutter SDK minimum rises, this could silently produce a misconfigured build. Already noted in Story 1.2.
- **isFdroid not wired to fdroid productFlavor** — `const bool isFdroid = bool.fromEnvironment('FDROID_BUILD')` is always `false` in fdroid builds because no `-DFDROID_BUILD=true` is passed by the fdroid flavor. Already tracked from Stories 1.1 and 1.2; wire via Fastlane lane or explicit Gradle task in the release pipeline story.

## Deferred from: code review of 1-2-encrypted-database-foundation (2026-06-11)

- **Hex key material in Dart heap (unzeroable GC memory)** — `hexKey` string and intermediate `List<int>` for key generation cannot be zeroed after use in a GC-managed runtime. Theoretical risk on sandboxed mobile; revisit if native FFI key handling is adopted.
- **TOCTOU race in EncryptionService.init()** — concurrent callers could generate two different keys; second write wins. Not exploitable in current single-caller `main()` architecture; revisit if background isolates access the service.
- **isFdroid constant unused** — `const bool isFdroid = bool.fromEnvironment('FDROID_BUILD')` declared but no conditional logic branches on it yet. Intentional placeholder; wire to flavor-specific behavior in Epic 2–5 stories.
- **Symptoms.rawValue untyped TextColumn** — no write-time validation on `type` discriminator or `rawValue` content. Type converters and sealed value types to be added in feature stories (2.4–2.6).
- **minSdk=23 vs local_auth biometrics requiring API 28** — `BiometricPrompt` is unavailable on API 23–27; devices in that range will receive runtime failures if biometrics are used unconditionally. Relevant for story 5.2 (App Lock); add graceful fallback then.
- **Encryption path not covered by tests** — `NativeDatabase.memory()` skips the `setup` callback entirely; the PRAGMA key path has zero test coverage. AC8 scope is limited to schema/table existence. Integration test for encryption belongs in a future QA story.
- **DB schema constraints missing** — no constraint ensures `endDate > startDate` in Cycles; no non-empty constraint on Symptoms `type`/`rawValue`. Application-layer validation to be added in Epic 2 feature stories.
- **Haptics 100ms Future.delayed in successPattern()** — unconditional delay blocks caller async context; platform channel scheduling is non-deterministic. Intentional spacing; revisit if user testing reveals inconsistency.
- **LazyDatabase error propagation (getApplicationDocumentsDirectory throws)** — no try/catch wrapping the LazyDatabase body; storage permission denial or iOS sandbox errors propagate as unhandled. Framework-managed in most cases; add explicit error screen if crash reports surface this path.
- **DateFormatter catch(_) too broad** — `catch (_)` in `formatDate()` silently swallows all exception types including programming errors (TypeError, AssertionError). Low priority; constrain to `MissingLocaleException` or equivalent if locale-related crashes surface.

## Deferred from: code review of 1-4-navigation-shell-and-startup-gate (2026-06-11)

- **Couverture tests startup gate UI (PrivacyScreen / AppLockScreen)** — `widget_test.dart` ne vérifie que le chemin `ready` via mock prefs; les chemins onboarding/locked ne sont pas couverts en widget test. Suffisant pour le scope minimal de la story.
- **Textes placeholder hardcodés en anglais** — Les 6 écrans placeholder utilisent des strings EN non localisées; les labels de nav sont localisés (AC #10). À traiter lors de l'implémentation complète des écrans (stories 1.5+).
- **Index tab non persisté entre sessions** — `_activeTabIndexProvider` est en mémoire; l'index est perdu si `MainNavigation` est démonté. Hors AC story 1.4.
- **IndexedStack monte les 4 tabs eagerly** — Tous les écrans placeholder sont initialisés au montage. Optimisation perf possible plus tard.
- **Pas de deep linking / routing déclaratif** — Aucun GoRouter ou équivalent; notifications/intents ne peuvent pas cibler un tab. Epic future.
- **Pas de tests accessibilité pour la barre de navigation** — Semantics/focus order non testés. Hors AC.
- **Pas d'écran d'erreur explicite au startup gate** — Erreurs provider non gérées dans `app.dart`; fallback implicite via `.asData?.value ?? false`. Spec silencieuse sur UX erreur.
- **Tests startup_state ne couvrent pas le chemin AsyncLoading** — Les 3 tests awaite les futures avant lecture du provider; le comportement onboarding-par-défaut pendant le chargement n'est pas testé. Couverture optionnelle, non bloquante.

## Deferred from: code review of 1-5-first-launch-privacy-screen (2026-06-11)

- **Guard `state.hasValue` dans `markPrivacySeen()` vérifié après l'écriture async** — `settings_notifier.dart` vérifie `if (!state.hasValue) return` seulement après `prefs.setBool` ; dans une race condition (tap avant résolution du build), la prefs est écrite mais l'état in-memory n'est pas mis à jour. Survivable mais fragile. Adresser lors d'un refactor settings.
- **`startupStateProvider` auto-dispose — flicker transitoire possible** — Si le Consumer ancêtre se démonte et remonte brièvement après `markPrivacySeen()`, le provider est recréé et peut retourner `onboarding` pendant un frame si `settingsProvider` n'a pas encore résolu. Architecture pre-existing.
- **Claim "no internet permission" non vérifié au build** — La déclaration `privacyBlock2` est une promesse forte mais rien n'empêche une dépendance future d'ajouter la permission réseau silencieusement. Adresser dans une story CI/sécurité : ajouter un lint ou check sur `AndroidManifest.xml`.
- **Disclaimer médical sans référence à un professionnel de santé** — Les régulations EU MDR et FDA recommandent une directive vers un professionnel de santé. Décision produit/légale pour une future story.
- **`startupStateProvider` AsyncError path non testé** — Si `settingsProvider` émet `AsyncError` (corruption SharedPreferences), le fallback `onboarding` est le comportement attendu mais n'est pas couvert par un test. Pre-existing gap dans `startup_state_test.dart`.
- **Test 200% scale — assertion `>= 52` triviale** — Le `SizedBox(height: 52)` contraint le bouton à exactement 52dp quelle que soit l'échelle ; l'assertion `greaterThanOrEqualTo(52)` est toujours vraie. La vraie garde est `tester.takeException()`. Adresser si un test de clipping visuel plus robuste est souhaité.

## Deferred from: code review of 2-1-log-period-start-cycle-stack-and-calendar-foundation (2026-06-12)

- **`bleedingIntensity` column and enums unused** — `BleedingIntensity`, `CyclePhase` enums + DB column exist but are not wired to the `Cycle` entity or mapper; spec-acknowledged deferral to Story 2.2.
- **`updateCycle`/`deleteCycle` stub `UnimplementedError`** — repository methods intentionally unimplemented; wired in Story 2.3.
- **`Cycle(id: 0)` update key ambiguity** — `id: 0` sentinel for new cycles may cause confusion when `updateCycle` is implemented; design the update companion constructor carefully in Story 2.3.
- **`markFabPulseSeen` calls `SharedPreferences.getInstance()` directly** — pre-existing pattern from `markPrivacySeen()` in Story 1.5; breaks unit-test isolation. Refactor during a settings-layer cleanup story.
- **`onUpgrade` silent no-op for unrecognized schema versions** — only handles `from==1 to==2`; future migrations may silently skip if version logic is not extended. Add an assertion or error for unrecognized upgrade paths in the next schema migration story.
- **`deleteCycle` returns 0 silently for missing row** — DAO returns affected row count; caller cannot distinguish success from no-op. Return a typed result or throw `NotFoundException` in Story 2.3 implementation.
- **Sheet dismiss animation not configured to 200ms ease-in** — AC 10 specifies 200ms ease-in dismiss; `showModalBottomSheet` uses Material default. Address as visual polish in Story 2.3 or 2.4.
- **`drift_schemas/drift_schema_v1.json` migration sequencing** — dev record lists file as created; cannot verify from diff alone that schema was exported before Dart code was modified. Enforce via a pre-commit hook or CI step.

## Deferred from: code review of 2-1-log-period-start-cycle-stack-and-calendar-foundation Pass 3 (2026-06-12)

- **Sheet animation timing (300ms open ease-out / 200ms dismiss ease-in)** — `transitionAnimationController` avec un `AnimationController` partagé dans `CalendarScreen` introduit des bugs de cycle de vie (double-dispose si navigation pendant que la sheet est ouverte, crash sur double-tap, reverseDuration non respecté). Implémenter correctement en Story 2.4 (month navigation & animations) avec un contrôleur por-sheet ou une approche `RouteTransitionsBuilder`.

## Deferred from: code review of 2-1-log-period-start-cycle-stack-and-calendar-foundation Pass 2 (2026-06-12)

- **Two simultaneous sheets bypass duplicate-save guard** — double tap FAB+cell (or two cells) insère deux cycles avec le même startDate avant que le guard async ne bloque le second; aucune contrainte UNIQUE en DB. Fix propre = contrainte DB ou mutex screen-level; déférer à Story 2.3 (contraintes DB).
- **FAB animation `then()` non exécuté sur force-kill** — `TickerFuture` est annulé lors du dispose OS; `markFabPulseSeen()` ne s'appelle pas; la pulse rejoue au prochain lancement jusqu'à complétion naturelle. Limitation Flutter lifecycle; impact UX mineur.
- **Migration onUpgrade cumulative gap (v1→v3 path)** — structure actuelle ne gère que `from==1 to==2`; une future migration v3 depuis v1 sautera l'ajout de `bleedingIntensity`. Documenter un pattern cumulatif et tester les chemins multi-version lors de la prochaine story de schema.

## Deferred from: code review of 1-5-first-launch-privacy-screen 3rd pass (2026-06-12)

- **`local_auth ^3.0.0` bump majeur** — Aucun call site existant avant Story 5.2 (App Lock Setup). Vérifier l'API `LocalAuthentication.authenticate()` (signature modifiée dans 3.x) avant d'implémenter Story 5.2.
- **`flutter_local_notifications ^22.0.0` bump majeur** — API de setup Android (canaux, permissions) réécrite depuis 18.x. Vérifier constructeurs et `requestPermissions()` lors de Story 4.1.
- **`fl_chart ^1.2.0` bump majeur depuis 0.69** — Constructeurs `LineChart` / `BarChart` modifiés en 1.x. Vérifier les breaking changes avant Stories 3.2-3.3.
- **`sqlite3_flutter_libs 0.6.0+eol`** — Version marquée end-of-life dans pubspec.lock. Surveiller une version de remplacement ou un fork maintenu avant d'ajouter des fonctionnalités DB critiques.
- **`FlutterLogo` placeholder dans PrivacyScreen** — À remplacer par `Image.asset('assets/icon/app_icon.png', width: 80, height: 80)` lors de la configuration des assets app icon (story future).
- **Background dark mode PrivacyScreen** — `colorScheme.primaryContainer` en dark mode ≠ `AppColors.primarySurfaceTint` (#F5EAF5) de la spec AC2. Décision intentionnelle prise en 1ère review pour le support dark mode. Revisiter si le design system dark mode est formalisé.

## Deferred from: code review of 2-2-log-period-end-and-bleeding-intensity 3rd pass (2026-06-13)

- **Fermeture silencieuse sur doublon de startDate sans feedback utilisateur** — en mode création, quand un doublon de startDate est détecté, la sheet se ferme silencieusement sans notifier l'utilisateur ; toute sélection (intensité, fin de règles) est discarded. Décision UX intentionnelle Story 2.1 ; Story 2.3 redesigne le flux édition.

## Deferred from: code review of 2-2-log-period-end-and-bleeding-intensity (2026-06-12)

- **`copyWith` null-clearing limitation (`endDate`/`bleedingIntensity`)** — `field ?? this.field` pattern in `Cycle.copyWith` cannot clear nullable fields to `null`. Documented known limitation; `_save()` correctly constructs `Cycle(...)` explicitly as workaround. Address with sentinel/wrapper pattern if future callers need null-clearing semantics.
- **Open-cycle `DateTime.now()` boundary — midnight edge case** — `_cycleForDate` and `_findCycleForDate` use `cycle.endDate ?? DateTime.now()` as end boundary; a cell rendered exactly at midnight may briefly mismatch if `DateTime.now()` ticks between two evaluations. Pre-existing pattern from Story 2.1; impact is cosmetic and transient.
- **`_existingCycle` stale after error recovery path** — `_initialized = true` prevents re-init when `cycleProvider` emits a new value after a failed save; if the sheet stays open after a save error, `_existingCycle` reflects pre-error state. Self-heals by closing and reopening the sheet. Consider resetting `_initialized` in the error catch block in a future DayDetailSheet refactor.
- **End-date validation absent for new-cycle insert path** — `_save()` only validates `endDate < startDate` when `_existingCycle != null`; insert path is unguarded. Cannot trigger with current UI (startDate == endDate == widget.date), but becomes a latent gap if a future UI allows selecting a different end date on creation.
- **Init logic duplicated between `initState` and `_initFromCycles`** — same cycle-init logic written twice; maintenance risk if initialization logic changes. Refactor to a shared `_applyExistingCycle(Cycle?)` helper in a future DayDetailSheet overhaul.
- **UI state not rolled back on save failure** — after a failed `updateCycle`, `_bleedingIntensity` / `_periodEndSelected` retain the unsaved intended state; DB still has the old values. The SnackBar error is shown and retry works, but the sheet visually shows state that was never persisted. Consider resetting to `_existingCycle` values in the catch block.
- **`UpdateCycleUseCase` test covers only the delegation happy path** — error-propagation (repository throwing `DatabaseException`) and the notifier's `state = AsyncValue.error` pattern are not tested. Spec AC11 minimum met; add error-path test during a dedicated test-coverage story.

## Deferred from: code review of 2-3-edit-and-delete-cycle-entries.md 2nd pass (2026-06-16)

- **`_hasUnsavedChanges` forced `_periodStartSelected=true` in edit mode** — initial snapshot matches the forced `true` value, making the dirty-check internally consistent but semantically disconnected from the Cycle's actual startDate. Address during a future DayDetailSheet overhaul if edit-mode dirty detection becomes unreliable.
- **`state=AsyncValue.error` silently cleared by `ref.invalidateSelf()`** — `deleteCycle` (and `updateCycle`) set error state then immediately schedule invalidation; any widget watching `cycleProvider` for error state never observes the error. Error display path relies entirely on rethrow+SnackBar. Intentional pattern; revisit if an error-observing listener is added.
- **`PopScope(canPop: false)` snap-back for pristine sheets** — a clean sheet snaps back briefly on first swipe before `onPopInvokedWithResult` dismisses it programmatically. Documented in spec as expected. Rapid double-back during discard dialog can leave sheet open if `mounted=false`. Address if user testing reveals UX friction.
- **Delete confirmation wording misleads on multi-day cycles** — dialog says "Delete entry for {date}?" but deletes the entire cycle. Spec-prescribed wording (AC#4). Revisit in a future UX pass: e.g., "Delete period starting [startDate]?".
- **`_canPop` not reset after failed pop** — once set to `true`, if `navigator.pop()` is skipped (`!mounted`), `_canPop` remains `true` and the unsaved-changes guard is permanently disabled. Practical impact near-zero (widget is disposing). Fix by resetting `_canPop = false` when the pop is skipped.

## Deferred from: code review of 2-3-edit-and-delete-cycle-entries.md (2026-06-13)

- **Timezone shift bug in date extraction utility** — `_dateOnly` calls `dt.toLocal()` before extracting date components, potentially shifting dates by one day for users in negative offsets if dates are stored as UTC midnights. Pre-existing design pattern.
- **Duplicated date extraction and cycle-matching logic** — `_dateOnly` is duplicated across three files, and `_cycleForDate` is duplicated between `CalendarScreen` and `DayDetailSheet`. Pre-existing / intentional duplication for decoupling.
- **Fragile and moving-target fallback in cycle date matching** — `_cycleForDate` uses `DateTime.now()` as fallback for ongoing cycles' endDate, which might not match tomorrow's cell. Pre-existing logic.
- **Race conditions / unsafe interactions during loading** — `CalendarScreen` allows long-press/tap during loading state. Pre-existing behavior.
- **Raw error message displayed in CalendarScreen** — Error display shows raw `e.toString()`. Pre-existing pattern.
- **Inadequate unit test coverage for deleteCycle** — Unit tests only cover happy path of use case, not error paths or notifier states. Pre-existing testing pattern.
- **DayDetailSheet initialization overwritten on async load** — Edits made before the first load of `cycleProvider` completes can be overwritten when the load completes. Pre-existing race condition.

