---
baseline_commit: 914fc6b4b274aa1882bb66191f47396512e8d41a
---

# Story 1.2: Encrypted Database Foundation

Status: done

<!-- Note: Validation is optional. Run validate-create-story for quality check before dev-story. -->

## Story

As a user,
I want my health data to be encrypted on-device from the first time I open the app,
so that my cycle and symptom data remains protected even if my device is physically compromised.

## Acceptance Criteria

1. `EncryptionService.init()` reads `flutter_secure_storage` for key `'db_key'`; finding null, it generates a cryptographically random AES-256 key, writes it to secure storage, and returns it.
2. On subsequent launches, the existing key is read from secure storage without regeneration.
3. `AppDatabase` (Drift) opens only after receiving the key from `EncryptionService`, using SQLite3MultipleCiphers (NOT `sqlcipher_flutter_libs`).
4. `core/errors/app_exception.dart` defines a sealed class `AppException` with at least `DatabaseException` and `ValidationException` subtypes.
5. `main.dart` calls `EncryptionService.init()` before `runApp()`, passes the key to `AppDatabase.open()`, then wraps the app in `ProviderScope`.
6. `core/utils/haptics.dart` defines `HapticFeedback` wrappers: `lightImpact()`, `mediumImpact()`, `successPattern()`.
7. `core/utils/date_formatter.dart` provides a `formatDate(DateTime, BuildContext)` helper (presentation layer only).
8. A test `test/core/database/app_database_test.dart` using `NativeDatabase.memory()` verifies the schema opens and the `cycles` + `symptoms` tables exist.

## Tasks / Subtasks

- [x] Task 1: Create EncryptionService (AC: 1, 2)
  - [x] Implement `lib/core/security/encryption_service.dart` with `flutter_secure_storage`.
  - [x] Generate 32 cryptographically random bytes, encode as base64, store as `'db_key'`.
  - [x] `init()` returns the base64-decoded key bytes as `Uint8List`.
- [x] Task 2: Create AppDatabase with Drift (AC: 3)
  - [x] Implement `lib/core/database/app_database.dart` with Drift.
  - [x] Annotate with `@DriftDatabase(tables: [Cycles, Symptoms])` — do NOT create a settings table (settings use `shared_preferences`).
  - [x] Pass encryption key via `NativeDatabase` `setup` callback using `PRAGMA key`.
  - [x] Define `Cycles` table: `id` (autoIncrement), `startDate`, `endDate` (nullable), `createdAt`, `updatedAt` — all DateTime columns use `DateTimeAsIntConverter` (stored as Unix ms int).
  - [x] Define `Symptoms` table: `id` (autoIncrement), `date`, `type` (TEXT), `rawValue` (TEXT), `note` (nullable TEXT), `createdAt` — DateTime columns use `DateTimeAsIntConverter`.
  - [x] Set `schemaVersion = 1` and define `MigrationStrategy(beforeOpen: (details) async {})`.
  - [x] Run `dart run build_runner build --delete-conflicting-outputs` to generate `app_database.g.dart`.
- [x] Task 3: Create AppException sealed class (AC: 4)
  - [x] Create `lib/core/errors/app_exception.dart`.
  - [x] Define `DatabaseException` and `ValidationException` subtypes.
- [x] Task 4: Create Utilities (AC: 6, 7)
  - [x] Implement `lib/core/utils/haptics.dart`.
  - [x] Implement `lib/core/utils/date_formatter.dart`.
- [x] Task 5: Refactor main.dart (AC: 5)
  - [x] Make `main()` async; call `WidgetsFlutterBinding.ensureInitialized()` as FIRST statement.
  - [x] Await `EncryptionService.init()` to get the key.
  - [x] Call `AppDatabase.open(key)` to get the database instance.
  - [x] Wrap `MyApp` in `ProviderScope` with `overrides: [appDatabaseProvider.overrideWithValue(db)]`.
  - [x] Remove counter demo boilerplate; **preserve the `isFdroid` constant** at the top.
- [x] Task 6: Testing (AC: 8)
  - [x] Create `test/core/database/app_database_test.dart`.
  - [x] Use `NativeDatabase.memory()` (unencrypted — correct for in-memory schema tests).
  - [x] Assert `cycles` and `symptoms` tables exist and the schema version is 1.

## Dev Notes

### Architecture Rules

- **File location conflict resolved**: `encryption_service.dart` belongs at `lib/core/security/encryption_service.dart` (epics spec). Architecture.md shows it inside `core/database/` — epics take precedence; use `core/security/`.
- **Encryption**: Use `sqlite3_flutter_libs` (SQLite3MultipleCiphers). Never `sqlcipher_flutter_libs` (obsolete).
- **Key Management**: `EncryptionService` is the SOLE accessor of `flutter_secure_storage`. Key never exposed outside it.
- **Settings NOT in Drift**: `cycles` and `symptoms` tables only. Settings (theme, locale, `hasSeenPrivacyScreen`) go in `shared_preferences` — do not create a Drift settings table.
- **Error Handling**: Map `DriftException` → `AppException` inside the Repository. Never let Drift exceptions reach the UI. No `print()`.
- **Layer Separation**: Drift entities (`CycleData`, `CyclesCompanion`) stay in `data/`. Never in `domain/` or `presentation/`.
- **Codegen**: Run `dart run build_runner build --delete-conflicting-outputs`; commit `.g.dart` files.

### Encryption Implementation (Critical)

`EncryptionService.init()` must follow this exact pattern:

```dart
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

static const _storage = FlutterSecureStorage();
static const _keyName = 'db_key';

static Future<Uint8List> init() async {
  String? stored = await _storage.read(key: _keyName);
  if (stored == null) {
    final bytes = List<int>.generate(32, (_) => Random.secure().nextInt(256));
    stored = base64Encode(bytes);
    await _storage.write(key: _keyName, value: stored);
  }
  return base64Decode(stored);
}
```

### Drift Database Encryption (Critical)

Pass the key to `NativeDatabase` via the `setup` callback — this is how SQLite3MultipleCiphers receives the AES-256 key:

```dart
static AppDatabase open(Uint8List encryptionKey) {
  final hexKey = encryptionKey.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return AppDatabase(NativeDatabase.createInBackground(
    File(/* path from path_provider or similar */),
    setup: (rawDb) {
      rawDb.execute("PRAGMA key = \"x'$hexKey'\"");
    },
  ));
}
```

> **Note on path_provider**: `path_provider` is not a declared direct dependency in `pubspec.yaml`. Check if it is available as a transitive dependency (`flutter pub deps`). If not, add `path_provider: ^2.0.0` to `pubspec.yaml` before implementing the file path. The database file name should be `period_tracker.db` in `getApplicationDocumentsDirectory()`.

### ProviderScope Override Pattern (Critical)

`AppDatabase` is initialized BEFORE `ProviderScope`, so it is injected as an override — not via a normal provider factory. The `main.dart` pattern:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // MUST be first
  final key = await EncryptionService.init();
  final db = AppDatabase.open(key);
  runApp(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const MyApp(),
    ),
  );
}
```

`appDatabaseProvider` must be declared (with `@riverpod` codegen) somewhere in `core/database/` — likely `app_database.dart` itself — so it can be overridden here. The provider body can throw `UnimplementedError` since it is always overridden.

### Drift Table Schema Rules

- All `DateTime` columns: use Drift's `DateTimeAsIntConverter` (stored as Unix milliseconds int) — NEVER ISO strings.
- Enum columns: `TEXT` type with a custom `TextConverter` (future stories; establish the pattern now with `type` and `rawValue` as `text()` in Symptoms).
- `schemaVersion = 1` for initial schema.
- `MigrationStrategy(beforeOpen: (details) async {})` — even empty for v1; required by architecture.
- `@DriftDatabase(tables: [Cycles, Symptoms])` annotation on `AppDatabase`.

### Files to Modify

- `lib/main.dart` — UPDATE:
  - **Current state**: Standard Flutter counter demo + `const bool isFdroid = bool.fromEnvironment('FDROID_BUILD');`
  - **Changes**: `main()` async, `WidgetsFlutterBinding.ensureInitialized()` first, await `EncryptionService.init()`, `AppDatabase.open(key)`, `ProviderScope` with override. Remove counter boilerplate.
  - **Must preserve**: `isFdroid` constant — MUST remain intact.

### Files to Create

- `lib/core/security/encryption_service.dart`
- `lib/core/database/app_database.dart`
- `lib/core/database/app_database.g.dart` (generated — commit it)
- `lib/core/errors/app_exception.dart`
- `lib/core/utils/haptics.dart`
- `lib/core/utils/date_formatter.dart`
- `test/core/database/app_database_test.dart`

### Previous Story Intelligence

- `drift_dev` is pinned to `^2.31.0` (pubspec.yaml) due to analyzer version conflict with `custom_lint`. Do not upgrade.
- `lib/main.dart` contains `isFdroid` constant added in Story 1.1. Do not remove it.
- `lib/core/l10n/` already exists (created in Story 1.1). Do not re-create l10n files.

### Project Structure Notes

- All `core/` subfolders strictly under `lib/core/`.
- No barrel files (`index.dart`) in any folder.
- `lib/core/` currently only has `l10n/` — all other subfolders (`security/`, `database/`, `errors/`, `utils/`) are new.

### References

- [Source: _bmad-output/planning-artifacts/epics.md#Story 1.2]
- [Source: _bmad-output/planning-artifacts/architecture.md#Data Architecture]
- [Source: _bmad-output/project-context.md#Critical Implementation Rules]

## Review Findings — Round 2

- [x] [Review][Patch] REGRESSION — AppLifecycleListener not retained; stored in top-level _lifecycleListener variable [lib/main.dart]
- [x] [Review][Patch] main() no error handling — try/catch + DatabaseException handler with AppDatabase.deleteFile() for orphaned DB [lib/main.dart]
- [x] [Review][Patch] DatabaseException exposes key length — replaced with static message [lib/core/database/app_database.dart]
- [x] [Review][Patch] db.close() in onExitRequested not guarded — wrapped in try/catch [lib/main.dart]
- [x] [Review][Patch] widget_test NativeDatabase not closed — addTearDown(db.close) added [test/widget_test.dart]

- [x] [Review][Defer] catch(_) in DateFormatter too broad — masks programming errors [lib/core/utils/date_formatter.dart:12] — deferred, low priority

## Review Findings — Round 1

- [x] [Review][Patch] CRITICAL — PRAGMA key interpolation bug: `\$hexKey` is a literal `$hexKey` string at runtime — DB opens without encryption [lib/core/database/app_database.dart:55]
- [x] [Review][Patch] EncryptionService has no error handling — storage read/write failures and corrupt base64 crash app on launch with unhandled exception [lib/core/security/encryption_service.dart:10-17]
- [x] [Review][Patch] AppDatabase never closed — no lifecycle hook calls db.close(); WAL not flushed on forced quit [lib/main.dart:12]
- [x] [Review][Patch] widget_test.dart pumps MyApp() without ProviderScope — crashes when any widget reads appDatabaseProvider (throws UnimplementedError) [test/widget_test.dart:7]
- [x] [Review][Patch] FlutterSecureStorage missing AndroidOptions — not using encryptedSharedPreferences: true; key may not use Android Keystore on older devices [lib/core/security/encryption_service.dart:7]
- [x] [Review][Patch] DateTimeAsIntConverter — fromMillisecondsSinceEpoch without isUtc: true; silently converts UTC timestamps to local time on read [lib/core/database/app_database.dart:17]
- [x] [Review][Patch] DateFormatter — no fallback locale; MissingLocaleDataError crash on unsupported locale codes [lib/core/utils/date_formatter.dart:11]
- [x] [Review][Patch] encryptionKey not validated — empty or wrong-size Uint8List produces malformed PRAGMA key string [lib/core/database/app_database.dart:47]
- [x] [Review][Patch] No recovery path for wrong-key DB open — if keychain is cleared but DB file survives, all queries fail with no user-facing error or recovery [lib/core/database/app_database.dart:49-58]

- [x] [Review][Defer] Hex key material in Dart heap (unzeroable GC memory) [lib/core/database/app_database.dart:48] — deferred, theoretical on sandboxed mobile platform
- [x] [Review][Defer] TOCTOU race in EncryptionService.init() on concurrent calls [lib/core/security/encryption_service.dart:11] — deferred, not exploitable in single-caller main() architecture
- [x] [Review][Defer] isFdroid constant unused in this story [lib/main.dart:7] — deferred, intentional placeholder for future flavor-specific behavior
- [x] [Review][Defer] Symptoms.rawValue untyped TextColumn — no validation on write [lib/core/database/app_database.dart:39] — deferred, type converters added in feature stories
- [x] [Review][Defer] minSdk=23 vs local_auth biometrics requiring API 28 [android/app/build.gradle.kts] — deferred, relevant for story 5.2
- [x] [Review][Defer] Encryption path not covered by tests — AC8 scope limited to schema/table existence [test/core/database/app_database_test.dart] — deferred, integration test for future scope
- [x] [Review][Defer] DB schema constraints missing (endDate > startDate, empty strings in type/rawValue) — deferred, application-layer validation for feature stories
- [x] [Review][Defer] Haptics 100ms Future.delayed in successPattern() — deferred, intentional spacing between haptic pulses
- [x] [Review][Defer] LazyDatabase error propagation (getApplicationDocumentsDirectory throws) — deferred, framework-managed error

## Dev Agent Record

### Agent Model Used

gemini-2.5-pro

### Debug Log References

- Added `path_provider` to `pubspec.yaml`
- Created `DateTimeAsIntConverter` inside `app_database.dart` as drift 2.0+ `dateTime()` defaults to UNIX timestamp but story explicitly requested this converter class.
- Modified `widget_test.dart` to fix smoke test after removing counter boilerplate.

### Completion Notes List

- Implemented `EncryptionService` to securely generate and store the DB key.
- Created `AppDatabase` with `Cycles` and `Symptoms` tables using `sqlite3_flutter_libs` for AES-256 encryption.
- Registered Drift's `DateTimeAsIntConverter` manually to satisfy exact architectural requirements.
- Refactored `main.dart` to await encryption key generation, initialize the database, and inject it via `ProviderScope` override.
- Added `AppException` sealed class for consistent error mapping.
- Added utility classes for haptics (`AppHaptics` using `HapticFeedback` wrappers) and date formatting (`DateFormatter`).
- All tests pass, including the memory database test that verifies schema version 1 and table existence.

### File List

- `lib/core/security/encryption_service.dart`
- `lib/core/database/app_database.dart`
- `lib/core/database/app_database.g.dart`
- `lib/core/errors/app_exception.dart`
- `lib/core/utils/haptics.dart`
- `lib/core/utils/date_formatter.dart`
- `lib/main.dart`
- `test/core/database/app_database_test.dart`
- `test/widget_test.dart`
- `pubspec.yaml`
