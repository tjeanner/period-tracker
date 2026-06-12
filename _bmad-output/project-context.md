---
project_name: 'Period Tracker'
user_name: 'tan'
date: '2026-06-11'
sections_completed:
  ['technology_stack', 'language_rules', 'framework_rules', 'testing_rules', 'quality_rules', 'workflow_rules', 'anti_patterns']
status: 'complete'
rule_count: 52
optimized_for_llm: true
---

# Project Context for AI Agents

_Critical rules and patterns AI agents must follow when implementing code in this project. Focused on unobvious details that agents might otherwise miss._

---

## Technology Stack & Versions

- **Flutter SDK**: Dart `^3.12.1` — mobile iOS + Android + F-Droid
- **Riverpod**: 3.0 with `@riverpod` codegen (build_runner required)
- **Drift**: 2.33.0+ with `sqlite3` v3.x using SQLite3MultipleCiphers (NOT `sqlcipher_flutter_libs` — obsolete)
- **flutter_secure_storage**: hardware-backed key storage (iOS Keychain, Android Keystore AES-GCM + RSA OAEP, API 23+)
- **flutter_local_notifications**: local-only, no FCM — F-Droid build is Google-services-free
- **local_auth**: `^2.x` — biometrics + PIN/password fallback chain
- **fl_chart**: open-source charts (line + bar), F-Droid compatible
- **flutter_lints** + **riverpod_lint** + **custom_lint**: linting via `analysis_options.yaml`
- **build_runner**: required for Riverpod + Drift code generation; `.g.dart` files are committed to git
- **Flutter gen-l10n** (built-in): localization, `l10n.yaml` at root, `.arb` files in `lib/core/l10n/`
- **url_launcher**: `^6.x` — bug reporting only (F8 Info)
- **F-Droid flag**: `const bool isFdroid = bool.fromEnvironment('FDROID_BUILD');`

---

## Critical Implementation Rules

### Language-Specific Rules

- **No `print()`**: `avoid_print` lint is enforced — health data must never appear in logs; use structured error types instead
- **Null safety**: `end_date` in `Cycle` entity is `DateTime?` (nullable) — cycle in progress; model nullability explicitly
- **Async patterns**: use `async/await` throughout; never expose raw `Future` chains in Notifiers
- **Enums → DB**: store enum values as `TEXT` (enum name string), mapped via custom `TextConverter` per enum (e.g., `BleedingIntensity.heavy` → `"heavy"`)
- **Dates → DB**: always store `DateTime` as `int` (Unix milliseconds) using Drift's `DateTimeAsIntConverter`; never use ISO text strings in the database
- **Platform checks**: `defaultTargetPlatform` and `Platform.isIOS` allowed only in `presentation/` layer — never in `domain/` or `data/`
- **No barrel files**: no `index.dart` in feature folders — bad for Flutter tree shaking; each file exports one primary class/function
- **Dart SDK constraint**: `sdk: ^3.12.1` — do not use language features unavailable in this version

### Framework-Specific Rules

#### Riverpod 3.0

- **Always use `@riverpod` codegen**: never write providers manually; `build_runner` generates `.g.dart` files
- **`AsyncNotifier<T>`**: for async state (DB reads, operations with loading); **`Notifier<T>`**: for sync UI state; for scalar UI state (e.g., active tab index) use an inline `Notifier<int>` subclass with `NotifierProvider` — `StateProvider` is removed in Riverpod 3
- **Provider naming (codegen)**: Riverpod 3 strips the `Notifier` suffix — `SettingsNotifier` → `settingsProvider`, `AppLockNotifier` → `appLockProvider`; function providers keep their name (e.g., `startupStateProvider`)
- **No `.valueOrNull`**: removed in Riverpod 3 — use `.asData?.value` to safely unwrap async state
- **`StreamNotifier<T>`**: for providers backed by Drift streams (reactive data); implement `build()` returning the stream
- **`ref.watch()`** only inside `build()` — **`ref.read()`** only inside action methods, never in `build()`
- **`select()`**: use to limit rebuilds when only a subset of state is needed
- **Auto-dispose**: all providers use auto-dispose to prevent memory leaks
- **No Singletons, no Service Locator**: all dependencies injected via Riverpod providers

#### AsyncValue UI Pattern (mandatory)

```dart
ref.watch(cyclesProvider).when(
  data: (cycles) => CycleList(cycles: cycles),
  loading: () => const CycleListSkeleton(),
  error: (e, st) => ErrorDisplay(message: e.toString()),
);
```

- Use `isRefreshing` to keep previous data on screen during refresh
- **Never** show `AsyncValue.loading` for local writes — they are instantaneous

#### Drift 2.33.0+

- **Encryption**: use SQLite3MultipleCiphers (NOT `sqlcipher_flutter_libs` — obsolete); AES-256 transparent at SQLite layer
- **Startup sequence** (mandatory): `EncryptionService.init()` → read/generate key via `flutter_secure_storage` → `AppDatabase.open(encryptionKey)` → ProviderScope
- **Migrations**: export schema JSON before every schema change, bump `schemaVersion`, define `MigrationStrategy` in `beforeOpen`
- **Drift entities stay in `data/`**: `CycleData`, `CyclesCompanion` never cross the `data/` boundary
- **Drift streams → Riverpod**: wire via `StreamNotifier.build()` returning `repository.watchX()`
- **Writes** (`insert`, `update`, `delete`): always via Notifier action methods, never direct DAO calls from UI

#### Navigation

- **Navigator 2.0 imperative**: no declarative router package; use `NavigatorState.push/pop`
- **4 tabs**: `IndexedStack` + `BottomNavigationBar`
- **App Lock gate**: `appLockProvider` (`AsyncNotifier`) + widget substitution at `MaterialApp.home` root — resolves before any app content renders

#### Startup Gate (two-level, mandatory)

```dart
@riverpod
StartupState startupState(Ref ref) {
  final hasSeenPrivacy = ref.watch(settingsProvider)
      .asData?.value?.hasSeenPrivacyScreen ?? false;
  if (!hasSeenPrivacy) return StartupState.onboarding;
  final isLocked = ref.watch(appLockProvider).asData?.value ?? false;
  if (isLocked) return StartupState.locked;
  return StartupState.ready;
}
```

Onboarding check runs before App Lock check — both must resolve before main content renders.

#### Localisation

- Use Flutter gen-l10n (built-in) exclusively — no third-party i18n package
- All user-visible strings in `.arb` files (`lib/core/l10n/app_en.arb`, `app_fr.arb`)
- Date formatting (DateTime → String) only in `presentation/` layer via `core/utils/date_formatter.dart`

### Testing Rules

- Tests mirror `lib/` exactly under `test/`: `lib/features/cycle/domain/use_cases/get_cycles_use_case.dart` → `test/features/cycle/domain/use_cases/get_cycles_use_case_test.dart`
- All test files must end with `_test.dart`
- E2E tests (Patrol) go in `test/e2e/`
- **Use cases**: pure Dart, no mocks needed — pass `List<Cycle>` directly (especially `ComputePredictionsUseCase`)
- **Repositories**: mock `ICycleRepository` interface with `mocktail`; never mock the Drift DAO directly
- **Notifiers**: test via `ProviderContainer` with overridden repository providers
- **Database tests**: use `NativeDatabase.memory()` for all Drift tests — never use a real file path
- **`predictions/` has no `data/` layer**: `ComputePredictionsUseCase` takes `List<Cycle>` as input — no DAO, no repository to mock
- **Domain layer tests have zero Flutter imports**: domain is pure Dart; `flutter_test` not required for use case tests
- **Never test Drift-generated code** (`.g.dart`): only test DAOs and repository implementations

### Code Quality & Style Rules

#### Naming Conventions

| Element | Convention | Example |
|---|---|---|
| Files | `snake_case.dart` | `cycle_repository_impl.dart` |
| Classes | `PascalCase` | `CycleRepositoryImpl` |
| Functions / variables | `camelCase` | `startDate`, `getCycles()` |
| Constants | `camelCase` with `k` prefix | `kDefaultGracePeriod` |
| Private members | `_camelCase` | `_db` |
| Repository interfaces | `I` prefix | `ICycleRepository` |
| Repository implementations | `Impl` suffix | `CycleRepositoryImpl` |
| Use cases | `VerbNounUseCase` | `GetCyclesUseCase`, `SaveCycleUseCase` |
| Notifiers | `FeatureNotifier extends _$FeatureNotifier` | `CycleNotifier extends _$CycleNotifier` |
| DB tables | `snake_case` plural | `cycles`, `symptoms` |
| DB columns | `snake_case` | `start_date`, `end_date` |

#### Architecture Layers — Import Rules (strictly enforced)

- `domain/` imports: **pure Dart only** — no `flutter/`, no `drift`, no `sqlite3`
- `data/` imports: Drift + `sqlite3` allowed — Drift entities (`CycleData`, `CyclesCompanion`) stay within `data/`
- `presentation/` imports: Flutter + Riverpod providers + domain entities — never Drift entities directly
- `core/database/` and `core/security/`: only place allowed to use `flutter_secure_storage` directly

#### Mapper Pattern (mandatory for data↔domain translation)

```dart
// features/cycle/data/mappers/cycle_mapper.dart
class CycleMapper {
  static Cycle toDomain(CycleData data) => ...
  static CyclesCompanion toCompanion(Cycle cycle) => ...
}
```

Every feature with a DB-backed entity must have a mapper in `data/mappers/`.

#### Error Handling

- Notifiers: `try/catch` → `state = AsyncValue.error(e, st)`
- Map `DriftException` → `AppException` inside the Repository — never let Drift exceptions reach the UI
- `AppException` is a sealed class in `core/errors/app_exception.dart`

#### Haptic Feedback

- Always in `presentation/` layer only, after Notifier confirms success
- Never in use cases or repositories
- Use wrappers from `core/utils/haptics.dart`

#### Security

- No health data in logs — `avoid_print` enforced by lint
- `EncryptionService` is the sole accessor of `flutter_secure_storage`; encryption key never exposed outside it
- Non-sensitive settings only in `shared_preferences` (theme, locale, grace period, `hasSeenPrivacyScreen`)
- Health data (cycles, symptoms) exclusively in the encrypted Drift database
- Zero network permission — no SDK with network access permitted

### Development Workflow Rules

#### Code Generation (build_runner)

- Run `dart run build_runner build --delete-conflicting-outputs` after any change to Riverpod `@riverpod` annotated files or Drift table definitions
- **Commit `.g.dart` files to git** — CI does not run build_runner; missing generated files break the build
- Never manually edit `.g.dart` files

#### Build Flavors

- **`standard`**: Play Store + App Store (all SDKs)
- **`fdroid`**: Google-services-free (no Firebase, FCM, Play Services)
- Build F-Droid: `flutter build apk --dart-define=FDROID_BUILD=true`
- productFlavors defined in `android/app/build.gradle`

#### CI/CD

- Pipeline: `analyze → test → build APK → build iOS (no-codesign)` via `.github/workflows/ci.yml`
- Releases via Fastlane (Play Store, App Store, F-Droid)
- `flutter analyze` must pass with zero errors before any PR

#### Localisation Workflow

- All new user-visible strings must be added to both `app_en.arb` and `app_fr.arb`
- Run `flutter gen-l10n` after `.arb` changes (`l10n.yaml` at project root)

### Critical Don't-Miss Rules

#### Forbidden Anti-Patterns

- **`print()`**: banned — use `AppException` typed errors instead
- **Direct DAO calls from Notifiers**: always go through Use Case → Repository → DAO
- **Health data in `shared_preferences`**: only non-sensitive settings allowed there
- **`setState()` in widgets with Riverpod access**: use Riverpod state exclusively
- **Barrel files (`index.dart`)**: never create in feature folders — breaks Flutter tree shaking
- **Drift entities outside `data/`**: `CycleData`, `CyclesCompanion` must never appear in `domain/` or `presentation/`
- **Flutter imports in `domain/`**: domain layer is pure Dart
- **`sqlcipher_flutter_libs`**: obsolete — use `sqlite3` v3.x with SQLite3MultipleCiphers via Drift 2.33.0+
- **Loading state for local writes**: local DB operations are instantaneous; never show a spinner for insert/update/delete
- **Direct `appDatabase` access in a Notifier**: always via Repository interface
- **Phase tint in dark mode**: never use `AppColors.phase*Tint` tokens in dark mode — apply `phaseColor.withValues(alpha: 0.15)` on `AppColors.darkSurface` directly in the widget; light-mode tint tokens are light-mode only

#### Critical Edge Cases

- **Partial cycle** (`end_date` is null): valid state — `Cycle.endDate` is `DateTime?`; UI must handle in-progress cycle display
- **First launch**: `hasSeenPrivacyScreen` defaults to `false` → startup gate routes to `PrivacyScreen` before any app content; app lock check only runs after acknowledgement
- **Encryption key bootstrap**: if `flutter_secure_storage.read('db_key')` returns null (first install), generate AES key, write to secure storage, then open DB — mandatory before any Drift operation
- **Background resume**: `AppLifecycleListener` triggers re-lock check; grace period from settings determines re-authentication requirement
- **F-Droid build**: if `isFdroid == true`, no Google Services calls anywhere — verified via productFlavors
- **Symptom `rawValue`**: stored as `TEXT` — enum name for typed symptoms, `"true"` for boolean symptoms (headache, acne) — never integer or boolean in DB
- **`predictions/` has no `data/` layer**: do not create a DAO or Repository for predictions — `ComputePredictionsUseCase` receives `List<Cycle>` from `PredictionsNotifier`

#### Accessibility (WCAG 2.1 AA — mandatory)

- Every interactive widget must have a `Semantics` label
- Touch targets minimum 44pt (iOS) / 48dp (Android)
- Support text scaling up to 200% — no hardcoded pixel heights that clip text
- Reduced motion: check `MediaQuery.of(context).disableAnimations`

---

## Usage Guidelines

**For AI Agents:**
- Read this file before implementing any code in this project
- Follow ALL rules exactly as documented — especially layer import rules and naming conventions
- When in doubt, prefer the more restrictive option
- `predictions/` intentionally has no `data/` layer — do not add one

**For Humans:**
- Keep this file lean and focused on agent needs
- Update when technology stack or architectural decisions change
- Remove rules that become obvious over time

_Last Updated: 2026-06-11_
