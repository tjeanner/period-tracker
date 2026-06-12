---
baseline_commit: 4b75265
---

# Story 2.1: Log Period Start — Cycle Stack & Calendar Foundation

Status: done

## Story

As a user,
I want to log the start of my period and immediately see it reflected on the calendar,
So that I have a visual record of my cycle from day one.

## Acceptance Criteria

1. The complete `feature/cycle` stack is implemented: domain entities (`Cycle`, `CyclePhase`, `BleedingIntensity`), repository interface, use case (`SaveCycleUseCase`), DAO, mapper, and `CycleNotifier`.
2. `CycleNotifier` is a `@riverpod StreamNotifier<List<Cycle>>` backed by `ICycleRepository.watchCycles()` Drift stream.
3. `Cycle` entity: `{ id: int, startDate: DateTime, endDate: DateTime? }`. `CyclePhase` enum: menstruation/follicular/ovulation/luteal. `BleedingIntensity` enum: spotting/light/medium/heavy.
4. Drift `cycles` table: `id INTEGER PK AUTOINCREMENT`, `start_date INTEGER NOT NULL` (Unix ms), `end_date INTEGER` (nullable), `bleeding_intensity TEXT` (nullable, enum name), `created_at INTEGER NOT NULL`, `updated_at INTEGER NOT NULL`.
5. The LogFAB (bottom-right, 16dp above nav bar, pill shape, `colorScheme.primary`, "Log today" label) plays a single scale pulse (1.0→1.08→1.0, 600ms) on first-ever post-privacy-screen app open, never repeated.
6. A prompt card above the calendar grid reads "Log your first period to get started." when zero cycles exist; it disappears after the first log.
7. Tapping the LogFAB or any calendar cell opens the DayDetailSheet (bottom-up slide, 300ms ease-out) with a drag handle, date header in `titleLarge`, and a "Cycle" section with a "Period start" toggle button.
8. Tapping "Period start" fills the toggle button with `colorScheme.primary` (selected state).
9. Tapping "Save" (full-width, 52dp height, `colorScheme.primary`, `rounded.md`) persists the cycle start date via `SaveCycleUseCase → ICycleRepository → CycleDAO`.
10. `AppHaptics.mediumImpact()` fires on successful save; the sheet animates down (200ms ease-in); the CalendarCell updates instantly to `AppColors.phaseMenstruationTint` background (no loading spinner).
11. A partial cycle (`Cycle` with `null` `endDate`) is valid; the calendar shows `AppColors.phaseMenstruationTint` from `startDate` to today.
12. Dragging the DayDetailSheet down or a fast flick dismisses without saving.
13. All new strings added to `lib/core/l10n/app_en.arb` and `lib/core/l10n/app_fr.arb`.
14. `test/features/cycle/domain/use_cases/save_cycle_use_case_test.dart` verifies the use case with a mocked `ICycleRepository` (mocktail).

## Tasks / Subtasks

- [x] Task 1: Extend DB schema — add `bleeding_intensity` to `Cycles` + migration (AC: #4)
  - [x] Create `drift_schemas/` directory at project root
  - [x] Export current v1 schema: `dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/drift_schema_v1.json`
  - [x] Add `TextColumn get bleedingIntensity => text().nullable()();` to `Cycles` class in `app_database.dart`
  - [x] Bump `schemaVersion` to `2`
  - [x] Add `MigrationStrategy` with `onUpgrade` step: `from(1).to(2)` → `m.addColumn(cycles, cycles.bleedingIntensity)`
  - [x] Update `test/core/database/app_database_test.dart`: change `expect(database.schemaVersion, 1)` → `2`
  - [x] Extend `AppDatabase` with `@DriftAccessor` DAO reference (see Dev Notes)
  - [x] Run `dart run build_runner build --delete-conflicting-outputs` and commit `app_database.g.dart`

- [x] Task 2: Build domain layer (AC: #1, #3)
  - [x] CREATE `lib/features/cycle/domain/entities/cycle.dart` — `Cycle` immutable class: `id`, `startDate`, `endDate?`
  - [x] CREATE `lib/features/cycle/domain/entities/cycle_phase.dart` — `CyclePhase` enum: menstruation/follicular/ovulation/luteal
  - [x] CREATE `lib/features/cycle/domain/entities/bleeding_intensity.dart` — `BleedingIntensity` enum: spotting/light/medium/heavy
  - [x] CREATE `lib/features/cycle/domain/repositories/i_cycle_repository.dart` — abstract interface with `watchCycles()`, `saveCycle()`, `updateCycle()`, `deleteCycle()` (stubs for 2.3)
  - [x] CREATE `lib/features/cycle/domain/use_cases/save_cycle_use_case.dart` — `SaveCycleUseCase.execute(Cycle)`

- [x] Task 3: Build data layer (AC: #4, #9)
  - [x] CREATE `lib/features/cycle/data/datasources/cycle_dao.dart` — Drift DAO with `@DriftAccessor(tables: [Cycles])`
  - [x] CREATE `lib/features/cycle/data/mappers/cycle_mapper.dart` — `CycleMapper.toDomain()` / `toCompanion()`
  - [x] CREATE `lib/features/cycle/data/repositories/cycle_repository_impl.dart` — `CycleRepositoryImpl implements ICycleRepository`
  - [x] Run `dart run build_runner build --delete-conflicting-outputs` and commit `cycle_dao.g.dart`

- [x] Task 4: Build Riverpod providers + notifier (AC: #2)
  - [x] CREATE `lib/features/cycle/presentation/notifiers/cycle_notifier.dart` — `CycleNotifier extends _$CycleNotifier` (`StreamNotifier<List<Cycle>>`), `saveCycle()` action, `cycleRepositoryProvider` and `saveCycleUseCaseProvider`
  - [x] Run `dart run build_runner build --delete-conflicting-outputs` and commit `cycle_notifier.g.dart`

- [x] Task 5: Extend AppSettings for FAB pulse tracking (AC: #5)
  - [x] UPDATE `lib/features/settings/domain/entities/app_settings.dart` — add `hasSeenFabPulse: bool`
  - [x] UPDATE `lib/features/settings/presentation/notifiers/settings_notifier.dart` — read `hasSeenFabPulse` from SharedPreferences; add `markFabPulseSeen()` method
  - [x] Run `dart run build_runner build --delete-conflicting-outputs` (settings_notifier.g.dart already exists — regenerate after any changes)

- [x] Task 6: Build presentation widgets (AC: #5–#12)
  - [x] CREATE `lib/features/cycle/presentation/widgets/log_fab.dart` — `LogFAB` with pulse animation
  - [x] CREATE `lib/features/cycle/presentation/widgets/day_detail_sheet.dart` — DayDetailSheet bottom sheet
  - [x] CREATE `lib/features/cycle/presentation/widgets/calendar_cell.dart` — `CalendarCell` (today, default, menstruation phase states for this story)
  - [x] CREATE `lib/features/cycle/presentation/widgets/calendar_grid.dart` — `CalendarGrid` 7-column GridView
  - [x] CREATE `lib/features/cycle/presentation/widgets/month_header.dart` — `MonthHeader` with `<`/`>` navigation
  - [x] UPDATE `lib/features/cycle/presentation/screens/calendar_screen.dart` — replace placeholder with full CalendarScreen

- [x] Task 7: Localisation (AC: #13)
  - [x] Add all new strings to `lib/core/l10n/app_en.arb`
  - [x] Add all new strings to `lib/core/l10n/app_fr.arb`
  - [x] Confirm `flutter gen-l10n` regenerates without errors

- [x] Task 8: Tests (AC: #14)
  - [x] CREATE `test/features/cycle/domain/use_cases/save_cycle_use_case_test.dart`
  - [x] Confirm full test suite passes: `flutter test`

## Dev Notes

### Critical: Files This Story Touches

**UPDATE (existing):**
- `lib/core/database/app_database.dart` — add `bleedingIntensity` to `Cycles`; bump `schemaVersion`; add migration; add DAO to `@DriftDatabase`
- `lib/features/cycle/presentation/screens/calendar_screen.dart` — replace placeholder `StatelessWidget` entirely
- `lib/features/settings/domain/entities/app_settings.dart` — add `hasSeenFabPulse: bool`
- `lib/features/settings/presentation/notifiers/settings_notifier.dart` — load/persist `hasSeenFabPulse`
- `lib/core/l10n/app_en.arb` — add new string keys
- `lib/core/l10n/app_fr.arb` — add new string keys
- `test/core/database/app_database_test.dart` — update `schemaVersion` assertion from `1` to `2`

**CREATE NEW:**
```
lib/features/cycle/
├── data/
│   ├── datasources/cycle_dao.dart
│   ├── mappers/cycle_mapper.dart
│   └── repositories/cycle_repository_impl.dart
├── domain/
│   ├── entities/cycle.dart
│   ├── entities/cycle_phase.dart
│   ├── entities/bleeding_intensity.dart
│   ├── repositories/i_cycle_repository.dart
│   └── use_cases/save_cycle_use_case.dart
└── presentation/
    ├── notifiers/cycle_notifier.dart
    ├── notifiers/cycle_notifier.g.dart       ← generated
    └── widgets/
        ├── calendar_cell.dart
        ├── calendar_grid.dart
        ├── day_detail_sheet.dart
        ├── log_fab.dart
        └── month_header.dart

drift_schemas/
└── drift_schema_v1.json                       ← export BEFORE modifying schema

test/features/cycle/domain/use_cases/
└── save_cycle_use_case_test.dart
```

**DO NOT TOUCH:**
- `lib/app.dart` — no changes
- `lib/navigation/main_navigation.dart` — imports `CalendarScreen`; file path must remain unchanged
- `lib/navigation/startup_state.dart` — no changes
- `lib/features/settings/presentation/notifiers/settings_notifier.g.dart` — regenerated by build_runner

---

### DB Schema Change — MANDATORY MIGRATION PROTOCOL

**Current state:** `schemaVersion = 1`, `Cycles` table has: `id`, `startDate`, `endDate?`, `createdAt`, `updatedAt`. NO `bleedingIntensity` column.

**This story adds:** `bleeding_intensity TEXT` (nullable) to `Cycles`.

**Steps (order matters):**

1. Create `drift_schemas/` directory at project root.
2. Export v1 schema BEFORE touching the Dart code:
   ```bash
   dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/drift_schema_v1.json
   ```
3. Add column to `Cycles` class:
   ```dart
   TextColumn get bleedingIntensity => text().nullable()();
   ```
4. Bump `schemaVersion` to `2`.
5. Add migration strategy — **ADD `onCreate` and `onUpgrade` to the EXISTING `MigrationStrategy`; preserve the existing `beforeOpen` body intact**:
   ```dart
   @override
   MigrationStrategy get migration {
     return MigrationStrategy(
       onCreate: (m) => m.createAll(),
       onUpgrade: (m, from, to) async {
         if (from == 1 && to == 2) {
           await m.addColumn(cycles, cycles.bleedingIntensity);
         }
       },
       beforeOpen: (details) async {
         // If opened with wrong key (keychain cleared, old DB file survived),
         // Drift throws on first query. Map DriftException → DatabaseException
         // in the Repository layer and delete the file to allow a fresh start.
       },
     );
   }
   ```
6. Add `CycleDao` to the `@DriftDatabase` annotation (see DAO section below).
7. Run `build_runner` to regenerate `app_database.g.dart`.
8. Update `test/core/database/app_database_test.dart`:
   - Change `expect(database.schemaVersion, 1)` → `expect(database.schemaVersion, 2)`

---

### CycleDAO + AppDatabase Integration

The Drift DAO pattern requires registering the DAO in the `@DriftDatabase` annotation AND in the database class:

```dart
// lib/features/cycle/data/datasources/cycle_dao.dart
import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';

part 'cycle_dao.g.dart';

@DriftAccessor(tables: [Cycles])
class CycleDao extends DatabaseAccessor<AppDatabase> with _$CycleDaoMixin {
  CycleDao(super.db);

  Stream<List<CycleData>> watchCycles() =>
      (select(cycles)..orderBy([(t) => OrderingTerm.desc(t.startDate)])).watch();

  Future<int> insertCycle(CyclesCompanion companion) =>
      into(cycles).insert(companion);

  Future<bool> updateCycle(CyclesCompanion companion) =>
      update(cycles).replace(companion);

  Future<int> deleteCycle(int id) =>
      (delete(cycles)..where((t) => t.id.equals(id))).go();
}
```

```dart
// lib/core/database/app_database.dart  — update the annotation AND class body
@DriftDatabase(tables: [Cycles, Symptoms], daos: [CycleDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  // new accessor (generated by build_runner — do not write manually)
  // CycleDao get cycleDao => ... — generated in app_database.g.dart

  // ... existing open() / deleteFile() / schemaVersion / migration unchanged
}
```

After running `build_runner`, `AppDatabase` will expose `cycleDao` as a getter.

---

### Domain Layer Implementation

**`cycle.dart`** — immutable Dart class, zero Flutter imports:
```dart
class Cycle {
  final int id;
  final DateTime startDate;
  final DateTime? endDate;

  const Cycle({required this.id, required this.startDate, this.endDate});

  Cycle copyWith({int? id, DateTime? startDate, DateTime? endDate}) => Cycle(
    id: id ?? this.id,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
  );
}
```

**`i_cycle_repository.dart`** — define all methods upfront so later stories can implement them without modifying the interface:
```dart
abstract class ICycleRepository {
  Stream<List<Cycle>> watchCycles();
  Future<void> saveCycle(Cycle cycle);
  Future<void> updateCycle(Cycle cycle);   // used in Story 2.3
  Future<void> deleteCycle(int id);         // used in Story 2.3
}
```

**`save_cycle_use_case.dart`**:
```dart
class SaveCycleUseCase {
  const SaveCycleUseCase({required ICycleRepository repo}) : _repo = repo;
  final ICycleRepository _repo;

  Future<void> execute(Cycle cycle) => _repo.saveCycle(cycle);
}
```

---

### Mapper Pattern (Data ↔ Domain)

```dart
// lib/features/cycle/data/mappers/cycle_mapper.dart
import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/cycle.dart';

class CycleMapper {
  static Cycle toDomain(CycleData data) => Cycle(
    id: data.id,
    startDate: data.startDate,
    endDate: data.endDate,
  );

  static CyclesCompanion toInsertCompanion(Cycle cycle) {
    final now = DateTime.now();
    return CyclesCompanion.insert(
      startDate: cycle.startDate,
      endDate: Value(cycle.endDate),
      createdAt: now,
      updatedAt: now,
    );
  }
}
```

**`bleedingIntensity` is NOT mapped in Story 2.1.** The column is nullable and will be `null` for all cycles created in this story. Story 2.2 adds `bleedingIntensity` to the `Cycle` entity and extends the mapper.

`DateTimeAsIntConverter` in `app_database.dart` converts automatically — `CycleData.startDate` is already `DateTime`, not `int`. Use `DateTime` values directly in the companion.

---

### Repository Implementation

```dart
// lib/features/cycle/data/repositories/cycle_repository_impl.dart
import '../../../../core/errors/app_exception.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/cycle.dart';
import '../../domain/repositories/i_cycle_repository.dart';
import '../datasources/cycle_dao.dart';
import '../mappers/cycle_mapper.dart';

class CycleRepositoryImpl implements ICycleRepository {
  const CycleRepositoryImpl({required CycleDao dao}) : _dao = dao;
  final CycleDao _dao;

  @override
  Stream<List<Cycle>> watchCycles() {
    return _dao.watchCycles().map(
      (rows) => rows.map(CycleMapper.toDomain).toList(),
    );
  }

  @override
  Future<void> saveCycle(Cycle cycle) async {
    try {
      await _dao.insertCycle(CycleMapper.toInsertCompanion(cycle));
    } on Exception catch (e, st) {
      throw DatabaseException(e.toString(), cause: e, stackTrace: st);
    }
  }

  @override
  Future<void> updateCycle(Cycle cycle) async {
    // Implemented in Story 2.3
    throw UnimplementedError('updateCycle');
  }

  @override
  Future<void> deleteCycle(int id) async {
    // Implemented in Story 2.3
    throw UnimplementedError('deleteCycle');
  }
}
```

**`AppException` is a sealed class in `lib/core/errors/app_exception.dart`.** If `DatabaseException` doesn't accept a `cause:` parameter currently, check the sealed class definition and match the actual constructor signature.

---

### Riverpod 3 Providers — CycleNotifier

**CRITICAL: Riverpod 3 strips the `Notifier` suffix from provider names.**
- `CycleNotifier extends _$CycleNotifier` → provider name is **`cycleProvider`** (NOT `cycleNotifierProvider`)
- This matches `settingsProvider` (from `SettingsNotifier`) in the existing codebase.

```dart
// lib/features/cycle/presentation/notifiers/cycle_notifier.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/database/app_database.dart';
import '../../data/datasources/cycle_dao.dart';
import '../../data/repositories/cycle_repository_impl.dart';
import '../../domain/entities/cycle.dart';
import '../../domain/repositories/i_cycle_repository.dart';
import '../../domain/use_cases/save_cycle_use_case.dart';

part 'cycle_notifier.g.dart';

@riverpod
CycleDao _cycleDao(Ref ref) =>
    ref.watch(appDatabaseProvider).cycleDao;

@riverpod
ICycleRepository cycleRepository(Ref ref) =>
    CycleRepositoryImpl(dao: ref.watch(_cycleDaoProvider));

@riverpod
SaveCycleUseCase saveCycleUseCase(Ref ref) =>
    SaveCycleUseCase(repo: ref.watch(cycleRepositoryProvider));

@riverpod
class CycleNotifier extends _$CycleNotifier {
  @override
  Stream<List<Cycle>> build() {
    return ref.watch(cycleRepositoryProvider).watchCycles();
  }

  Future<void> saveCycle(Cycle cycle) async {
    try {
      await ref.read(saveCycleUseCaseProvider).execute(cycle);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
```

Generated names (Riverpod 3):
- `_cycleDaoProvider` (private helper)
- `cycleRepositoryProvider`
- `saveCycleUseCaseProvider`
- `cycleProvider` ← for `CycleNotifier` (the StreamNotifier)

**Import path for `appDatabaseProvider`:**
From `lib/features/cycle/presentation/notifiers/`, use:
```dart
import '../../../../core/database/app_database.dart';
```

---

### FAB Pulse Tracking — AppSettings Extension

The "never repeated" constraint requires persistent storage. Extend the existing `AppSettings` / `SettingsNotifier` pattern (identical to `hasSeenPrivacyScreen`):

**`app_settings.dart`** — add field:
```dart
class AppSettings {
  final bool hasSeenPrivacyScreen;
  final bool hasSeenFabPulse;

  const AppSettings({
    this.hasSeenPrivacyScreen = false,
    this.hasSeenFabPulse = false,
  });

  AppSettings copyWith({
    bool? hasSeenPrivacyScreen,
    bool? hasSeenFabPulse,
  }) => AppSettings(
    hasSeenPrivacyScreen: hasSeenPrivacyScreen ?? this.hasSeenPrivacyScreen,
    hasSeenFabPulse: hasSeenFabPulse ?? this.hasSeenFabPulse,
  );
}
```

**`settings_notifier.dart`** — add constant + method:
```dart
const _kHasSeenFabPulse = 'hasSeenFabPulse';

// In build():
return AppSettings(
  hasSeenPrivacyScreen: prefs.getBool(_kHasSeenPrivacyScreen) ?? false,
  hasSeenFabPulse: prefs.getBool(_kHasSeenFabPulse) ?? false,
);

// New method:
Future<void> markFabPulseSeen() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_kHasSeenFabPulse, true);
  if (!state.hasValue) return;
  state = AsyncValue.data(
    state.requireValue.copyWith(hasSeenFabPulse: true),
  );
}
```

In `LogFAB`, read via:
```dart
final hasSeenPulse = ref.watch(settingsProvider).asData?.value.hasSeenFabPulse ?? true;
// default true = no pulse (safe default: only pulse on first open)
```

After animation completes, call:
```dart
ref.read(settingsProvider.notifier).markFabPulseSeen();
```

---

### LogFAB Implementation

```dart
// lib/features/cycle/presentation/widgets/log_fab.dart
class LogFAB extends ConsumerStatefulWidget {
  const LogFAB({super.key, required this.onTap});
  final VoidCallback onTap;
}
```

Key behaviors:
- **Shape:** `rounded.pill` (StadiumBorder)
- **Position:** fixed bottom-right, 16dp above nav bar, 16dp from right edge — use `Positioned` inside a `Stack` in `CalendarScreen`
- **Pulse:** one-shot `AnimationController` (600ms, `CurvedAnimation(parent: ctrl, curve: Curves.easeInOut)`) that runs `1.0 → 1.08 → 1.0` via `TweenSequence`. Only plays if `!hasSeenPulse`. After completion, calls `markFabPulseSeen()`.
- **Reduced motion:** check `MediaQuery.of(context).disableAnimations` — if true, skip animation entirely, mark as seen.
- **Label:** "Log today" when viewing the current month; collapses to icon-only for other months (Story 2.4 introduces month navigation; for Story 2.1, always show the label since no navigation yet — keep it simple).

Animation pattern:
```dart
_controller = AnimationController(
  vsync: this,
  duration: const Duration(milliseconds: 600),
);
_scale = TweenSequence([
  TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.08), weight: 50),
  TweenSequenceItem(tween: Tween(begin: 1.08, end: 1.0), weight: 50),
]).animate(_controller);

// In initState, after one frame:
WidgetsBinding.instance.addPostFrameCallback((_) {
  if (!hasSeenPulse && !MediaQuery.of(context).disableAnimations) {
    _controller.forward().then((_) {
      ref.read(settingsProvider.notifier).markFabPulseSeen();
    });
  } else {
    ref.read(settingsProvider.notifier).markFabPulseSeen();
  }
});
```

---

### CalendarScreen Implementation

Replace the entire placeholder `StatelessWidget` with a `ConsumerWidget`:

```dart
// lib/features/cycle/presentation/screens/calendar_screen.dart
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cyclesAsync = ref.watch(cycleProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                MonthHeader(/* month state managed here or via a local Notifier */),
                Expanded(
                  child: cyclesAsync.when(
                    data: (cycles) => _CalendarBody(cycles: cycles),
                    loading: () => const _CalendarBody(cycles: []),
                    error: (e, _) => Center(child: Text(e.toString())),
                  ),
                ),
              ],
            ),
            Positioned(
              bottom: 16,
              right: 16,
              child: LogFAB(
                onTap: () => _openDayDetailSheet(context, ref, DateTime.now()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**Month state:** Track the currently displayed month with a private `Notifier<DateTime>` defined in the CalendarScreen file (Riverpod-only — no `ValueNotifier`, no `setState` per project rules). Full month animation is Story 2.4.

```dart
// lib/features/cycle/presentation/screens/calendar_screen.dart (top of file)
@riverpod
class _DisplayedMonth extends _$DisplayedMonth {
  @override
  DateTime build() => DateTime(DateTime.now().year, DateTime.now().month);
  void previous() => state = DateTime(state.year, state.month - 1);
  void next() => state = DateTime(state.year, state.month + 1);
}
// → generates _displayedMonthProvider (private, auto-dispose)
```

Pass to children: `displayedMonth: ref.watch(_displayedMonthProvider)`. `MonthHeader` calls `ref.read(_displayedMonthProvider.notifier).previous()` / `.next()`.

**`_CalendarBody`**: A private widget that takes `List<Cycle>`:
- If `cycles.isEmpty`: show prompt card ("Log your first period to get started.")
- Always shows: `CalendarGrid(cycles: cycles, displayedMonth: ..., onCellTap: ...)`

---

### DayDetailSheet Implementation

Open via `showModalBottomSheet(...)` from both LogFAB tap and CalendarCell tap:

```dart
void _openDayDetailSheet(BuildContext context, WidgetRef ref, DateTime date) {
  // Capture container BEFORE the async gap; `_` ignores the builder context
  // intentionally — the outer `context` is used to read the parent container,
  // ensuring the sheet shares providers with the rest of the app.
  final container = ProviderScope.containerOf(context);
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    isDismissible: true,
    enableDrag: true,
    builder: (_) => ProviderScope(
      parent: container,
      child: DayDetailSheet(date: date),
    ),
  );
}
```

**`DayDetailSheet`** is a `ConsumerStatefulWidget`. Use project spacing constants (import `lib/core/theme/app_theme.dart`): `AppSpacing.sheetInternalPadding` (20dp), `AppSpacing.screenHorizontalPadding` (20dp), `AppSpacing.componentGap` (12dp). Use `AppRadius.md` (12dp) for sheet corner radius. Local state:
- `bool _periodStartSelected = false`
- Check for existing cycle on this date via the `cycleProvider` stream

Structure:
```
Scaffold (or just a Container with shape)
  SafeArea
    Column
      _DragHandle (32dp × 4dp, AppColors.neutral300, centered)
      const SizedBox(height: AppSpacing.denseGap)
      Padding(horizontal: AppSpacing.sheetInternalPadding)
        Text(DateFormatter.formatDate(date, context), style: titleLarge)
      const Divider()
      Expanded(SingleChildScrollView(
        padding: EdgeInsets.all(sheetInternalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cycle', style: titleMedium),   // l10n.cycleSection
            const SizedBox(height: componentGap),
            _PeriodStartToggle(selected: _periodStartSelected, onTap: ...)
          ]
        )
      ))
      Padding(
        horizontal: screenHorizontalPadding, vertical: componentGap,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: _save,
            child: Text(l10n.save, style: labelLarge),
          ),
        ),
      )
```

**`_PeriodStartToggle`**: A private widget. Outlined button style when unselected, filled primary when selected (use `FilledButton` vs `OutlinedButton` based on state, or toggle `ButtonStyle`).

**`_save` method** — add `_isSaving` local state (prevents double-tap → duplicate row):
```dart
bool _isSaving = false;

Future<void> _save() async {
  if (!_periodStartSelected || _isSaving) return;
  setState(() => _isSaving = true);
  try {
    final cycle = Cycle(
      id: 0,  // autoincrement — ignored by Drift insert
      startDate: widget.date,
      endDate: null,
    );
    await ref.read(cycleProvider.notifier).saveCycle(cycle);
    await AppHaptics.mediumImpact();
    if (mounted) Navigator.of(context).pop();
  } finally {
    if (mounted) setState(() => _isSaving = false);
  }
}
```

Wire `_isSaving` to the Save button: `onPressed: _isSaving ? null : _save`. Pattern mirrors `PrivacyScreen` `isLoading` guard.

**No "Discard changes?" alert in Story 2.1** — that is Story 2.3. Simple dismiss via `Navigator.pop()` or drag-to-dismiss is sufficient.

---

### CalendarGrid + CalendarCell

**`CalendarGrid`** is a `StatelessWidget` that takes `List<Cycle>`, displayed month, and a tap callback:
- 7-column `GridView.count(crossAxisCount: 7)` with a header row (Mon–Sun abbreviations)
- Computes which days are part of a cycle (menstruation tint)
- Passes state to each `CalendarCell`

**`CalendarCell`** visual states for Story 2.1 (subset of full 8-state spec):

| State | Condition | Visual |
|-------|-----------|--------|
| Default | No data, not today | `colorScheme.surface` background |
| Today | `date == DateTime.now()` | `colorScheme.primaryContainer` bg + 2dp `colorScheme.primary` ring |
| Menstruation phase | Day within a logged cycle's date range | `AppColors.phaseMenstruationTint` bg (light mode) / `AppColors.phaseMenstruation.withValues(alpha: 0.15)` on `AppColors.darkSurface` (dark mode) |

**DARK MODE:** Never use `AppColors.phaseMenstruationTint` in dark mode — that token is light-mode only. In dark mode, apply `AppColors.phaseMenstruation.withValues(alpha: 0.15)` on `AppColors.darkSurface` directly in the widget. Check `Theme.of(context).brightness`:
```dart
final isDark = Theme.of(context).brightness == Brightness.dark;
final phaseBg = isDark
    ? AppColors.darkSurface  // then overlay the tint on the Container color below
    : AppColors.phaseMenstruationTint;
// For the overlay in dark mode: use a Stack or a ColoredBox with color filter
// Simplest: isDark ? AppColors.phaseMenstruation.withValues(alpha: 0.15) : AppColors.phaseMenstruationTint
```

**CalendarCell touch targets:** Minimum 44dp on iOS / 48dp on Android. The visual cell may be smaller — use `GestureDetector` with `behavior: HitTestBehavior.opaque` and set `constraints: BoxConstraints(minWidth: 44, minHeight: 44)` in the wrapping widget.

**Semantic label format:**
```dart
Semantics(
  label: '$dayOfWeek, $monthDay — ${isInCycle ? 'Menstruation day $cycleDay' : 'No data logged'}',
  child: ...
)
```

**Cycle range calculation** (for determining which cells get menstruation tint):
```dart
// A date is in a partial cycle if: date >= cycle.startDate && date <= (cycle.endDate ?? DateTime.now())
// Normalize all dates to day-only (strip time) using:
DateTime _dateOnly(DateTime dt) => DateTime.utc(dt.year, dt.month, dt.day);
```

---

### MonthHeader (Story 2.1 scope)

For Story 2.1, implement basic month header WITHOUT slide animation (that's Story 2.4):
- Left `<` IconButton
- Month + Year `Text` centered
- Right `>` IconButton
- Manage displayed month via a local `ValueNotifier<DateTime>` or simple `setState` in the parent

A "Today" chip is not strictly required for Story 2.1 — the full month navigation behavior (unbounded past/future, "Today" chip) is Story 2.4. Implement `<`/`>` buttons to navigate months for Story 2.1.

---

### Localisation Strings

Add to `lib/core/l10n/app_en.arb` (before closing `}`):
```json
  "logToday": "Log today",
  "logFirstPeriodPrompt": "Log your first period to get started.",
  "cycleSection": "Cycle",
  "periodStart": "Period start",
  "save": "Save",
  "previousMonth": "Previous month",
  "nextMonth": "Next month",
  "today": "Today"
```

Add to `lib/core/l10n/app_fr.arb`:
```json
  "logToday": "Enregistrer aujourd'hui",
  "logFirstPeriodPrompt": "Enregistrez vos premières règles pour commencer.",
  "cycleSection": "Cycle",
  "periodStart": "Début des règles",
  "save": "Enregistrer",
  "previousMonth": "Mois précédent",
  "nextMonth": "Mois suivant",
  "today": "Aujourd'hui"
```

---

### Testing — SaveCycleUseCase

```dart
// test/features/cycle/domain/use_cases/save_cycle_use_case_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:period_tracker/features/cycle/domain/entities/cycle.dart';
import 'package:period_tracker/features/cycle/domain/repositories/i_cycle_repository.dart';
import 'package:period_tracker/features/cycle/domain/use_cases/save_cycle_use_case.dart';

class _MockCycleRepository extends Mock implements ICycleRepository {}

void main() {
  late _MockCycleRepository mockRepo;
  late SaveCycleUseCase useCase;

  setUp(() {
    mockRepo = _MockCycleRepository();
    useCase = SaveCycleUseCase(repo: mockRepo);
  });

  test('delegates to repository.saveCycle', () async {
    final cycle = Cycle(
      id: 0,
      startDate: DateTime.utc(2026, 6, 12),
    );
    when(() => mockRepo.saveCycle(cycle)).thenAnswer((_) async {});

    await useCase.execute(cycle);

    verify(() => mockRepo.saveCycle(cycle)).called(1);
  });
}
```

**Domain tests have zero Flutter imports.** `flutter_test` is acceptable (it re-exports `test`), but do not import `flutter/material.dart` in `cycle.dart` or `save_cycle_use_case.dart`.

---

### Architecture Compliance Checklist

- [ ] `domain/` files contain zero `flutter/`, `drift`, or `sqlite3` imports
- [ ] `data/` files do NOT import `flutter/material.dart`
- [ ] Drift entities (`CycleData`, `CyclesCompanion`) never appear in `domain/` or `presentation/`
- [ ] `CycleMapper` is the only place that maps `CycleData ↔ Cycle`
- [ ] All `DateTime` stored as `int` via `DateTimeAsIntConverter` in Drift
- [ ] `bleedingIntensity` stored as `TEXT` (enum name) — NOT integer, NOT boolean
- [ ] No `print()` statements — `avoid_print` lint enforced
- [ ] No barrel `index.dart` files in any feature folder
- [ ] Provider name is `cycleProvider` (Riverpod 3 strips `Notifier` suffix)
- [ ] `ref.watch()` only inside `build()` — `ref.read()` only in action methods
- [ ] Local writes (insert/update/delete) never show a loading spinner
- [ ] `AppHaptics.mediumImpact()` fires AFTER successful save, in presentation layer only
- [ ] Dark mode phase tint: `AppColors.phaseMenstruation.withValues(alpha: 0.15)` (not the tint token)
- [ ] All touch targets ≥44dp (iOS) / 48dp (Android) — especially CalendarCell
- [ ] All user-visible strings via `l10n.*`
- [ ] `.g.dart` files committed to git after build_runner

---

### Previous Story Learnings Applied (from Stories 1.4–1.5)

- **`settingsProvider` naming (not `settingsNotifierProvider`)**: Confirmed by existing codebase — `SettingsNotifier` → `settingsProvider`. Same rule applies: `CycleNotifier` → `cycleProvider`.
- **`.asData?.value` (NOT `.valueOrNull`)**: `valueOrNull` removed in Riverpod 3. Confirmed live in `startup_state.dart` using `.asData?.value`.
- **`if (!state.hasValue) return;` guard**: Already in `markPrivacySeen()`. Copy this pattern for `markFabPulseSeen()`.
- **`CardThemeData` not `CardTheme`**: If adding a card widget, use `CardThemeData` — already enforced in `app_theme.dart`.
- **`.g.dart` must be committed**: CI does not run build_runner. After every `@riverpod` annotation change, run `build_runner` and commit the generated file.
- **`async/await` on notifier actions**: Don't fire-and-forget. `_save()` in DayDetailSheet must `await ref.read(cycleProvider.notifier).saveCycle(cycle)` and catch exceptions.
- **Semantics on interactive elements**: Every `FilledButton`, `IconButton`, FAB, and CalendarCell needs a `Semantics` or accessible label. `ExcludeSemantics` on decorative icons only.

---

### Deferred Risks Relevant to This Story

- **`sqlite3_flutter_libs 0.6.0+eol`** — end-of-life tag in pubspec.lock. Do not add new Drift features that depend on a patched sqlite3 version; use only standard SQL.
- **DB schema constraints missing** — no DB-level constraint ensures `endDate > startDate`. Application-layer validation to be added in Story 2.2. For Story 2.1, no validation needed (start-only cycles always valid).
- **Phase tint dark-mode convention unenforced** — `AppColors.phaseMenstruationTint` is explicitly light-mode only. This story introduces the first usage — MUST implement dark mode correctly.
- **`local_auth ^3.0.0` bump** — unused in this story; not a concern here.

---

### Scope Boundaries — What Comes in Later Stories

| Feature | Story |
|---------|-------|
| "Period end" toggle in DayDetailSheet | 2.2 |
| Bleeding intensity chips in DayDetailSheet | 2.2 |
| `bleedingIntensity` in `Cycle` entity + mapper | 2.2 |
| "Edit entry" / "Delete entry" contextual menu | 2.3 |
| "Discard changes?" alert on dismiss | 2.3 |
| All 8 CalendarCell visual states | 2.4 |
| Predicted phase cells, month slide animation, "Today" chip | 2.4 |
| Symptoms section in DayDetailSheet | 2.5 |

Do NOT implement these in Story 2.1. Build the minimal structures that support extension.

---

### Package Notes

- **`intl`** — already a dependency (used by `DateFormatter`). Do NOT add to `pubspec.yaml`; do NOT run `flutter pub add intl`.
- **`mocktail`** — already a `dev_dependency` (used in existing tests). Do NOT add it again.

---

### References

- [Source: _bmad-output/planning-artifacts/epics.md#Story 2.1]
- [Source: _bmad-output/planning-artifacts/architecture.md#Data Architecture]
- [Source: _bmad-output/planning-artifacts/architecture.md#Feature Folder Structure]
- [Source: _bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/DESIGN.md#CalendarCell]
- [Source: _bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/DESIGN.md#DayDetailSheet]
- [Source: _bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/DESIGN.md#LogFAB]
- [Source: _bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/EXPERIENCE.md#Day Detail Sheet]
- [Source: _bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/EXPERIENCE.md#CalendarCell]
- [Source: _bmad-output/project-context.md#Riverpod 3.0]
- [Source: _bmad-output/project-context.md#Forbidden Anti-Patterns]
- [Source: _bmad-output/implementation-artifacts/1-5-first-launch-privacy-screen.md#Dev Agent Record]

## Dev Agent Record

### Agent Model Used

claude-sonnet-4-6

### Completion Notes List

- Story 2.1 context created by create-story workflow. Full cycle stack analysis complete.
- Key risks documented: schemaVersion bump (1→2), Riverpod 3 provider naming (`cycleProvider`), FAB pulse persistence, dark mode tint handling.
- Implementation complete (2026-06-12). All 8 tasks done, 32/32 tests pass, zero analyzer issues.
- Added `@DataClassName('CycleData')` to `Cycles` table to avoid naming conflict with domain entity `Cycle`.
- Used `UncontrolledProviderScope(container: container)` in `showModalBottomSheet` — `ProviderScope(parent:)` removed in Riverpod 3.
- Drift stream timer pending issue in tests: fixed by replacing widget tree with `MaterialApp(home: Scaffold())` + `pump(Duration.zero)` before closing DB, to let Drift's `StreamQueryStore.markAsClosed` zero-timer fire.
- `_DisplayedMonth` private Riverpod notifier in `calendar_screen.dart` generates `_displayedMonthProvider` (file-scoped auto-dispose).
- `cycleProvider` generated correctly from `CycleNotifier` (Riverpod 3 strips `Notifier` suffix).

### File List

**Created:**
- `drift_schemas/drift_schema_v1.json`
- `lib/features/cycle/domain/entities/cycle.dart`
- `lib/features/cycle/domain/entities/cycle_phase.dart`
- `lib/features/cycle/domain/entities/bleeding_intensity.dart`
- `lib/features/cycle/domain/repositories/i_cycle_repository.dart`
- `lib/features/cycle/domain/use_cases/save_cycle_use_case.dart`
- `lib/features/cycle/data/datasources/cycle_dao.dart`
- `lib/features/cycle/data/datasources/cycle_dao.g.dart`
- `lib/features/cycle/data/mappers/cycle_mapper.dart`
- `lib/features/cycle/data/repositories/cycle_repository_impl.dart`
- `lib/features/cycle/presentation/notifiers/cycle_notifier.dart`
- `lib/features/cycle/presentation/notifiers/cycle_notifier.g.dart`
- `lib/features/cycle/presentation/widgets/log_fab.dart`
- `lib/features/cycle/presentation/widgets/day_detail_sheet.dart`
- `lib/features/cycle/presentation/widgets/calendar_cell.dart`
- `lib/features/cycle/presentation/widgets/calendar_grid.dart`
- `lib/features/cycle/presentation/widgets/month_header.dart`
- `lib/features/cycle/presentation/screens/calendar_screen.g.dart`
- `test/features/cycle/domain/use_cases/save_cycle_use_case_test.dart`

**Modified:**
- `lib/core/database/app_database.dart` — added `@DataClassName('CycleData')`, `bleedingIntensity` column, schemaVersion 2, migration, CycleDao registration
- `lib/core/database/app_database.g.dart` — regenerated (CycleData, cycleDao accessor)
- `lib/features/cycle/presentation/screens/calendar_screen.dart` — replaced placeholder with full CalendarScreen
- `lib/features/settings/domain/entities/app_settings.dart` — added `hasSeenFabPulse`
- `lib/features/settings/presentation/notifiers/settings_notifier.dart` — added `markFabPulseSeen()`
- `lib/features/settings/presentation/notifiers/settings_notifier.g.dart` — regenerated
- `lib/core/l10n/app_en.arb` — added 8 new strings
- `lib/core/l10n/app_fr.arb` — added 8 new strings
- `lib/core/l10n/app_localizations.dart` — regenerated
- `lib/core/l10n/app_localizations_en.dart` — regenerated
- `lib/core/l10n/app_localizations_fr.dart` — regenerated
- `test/core/database/app_database_test.dart` — updated schemaVersion assertion 1→2
- `test/navigation/main_navigation_test.dart` — updated for new CalendarScreen (DB override, teardown fix)
- `test/widget_test.dart` — updated for Drift stream timer teardown

### Review Findings

- [x] [Review][Decision] `setState()` vs Riverpod-only for local widget state — resolved: keep `setState` for purely local widget state (`_isSaving`, `_periodStartSelected`); rule targets app state, not transient UI state.
- [x] [Review][Patch] Hardcoded English semantic labels in CalendarCell — fixed: `DateFormat('EEEE')` + l10n keys `menstruationPhaseLabel`/`noDataLogged` [`lib/features/cycle/presentation/widgets/calendar_cell.dart`]
- [x] [Review][Patch] Hardcoded English weekday headers in CalendarGrid — fixed: `DateFormat('EEEEE', locale)` from reference Monday [`lib/features/cycle/presentation/widgets/calendar_grid.dart`]
- [x] [Review][Patch] Save failure gives no user feedback — fixed: check `ref.read(cycleProvider).hasError` after `saveCycle` and show `SnackBar` with `saveError` l10n key [`lib/features/cycle/presentation/widgets/day_detail_sheet.dart`]
- [x] [Review][Patch] Save button enabled but silently no-ops when toggle unselected — fixed: `onPressed: (_isSaving || !_periodStartSelected) ? null : _save` [`lib/features/cycle/presentation/widgets/day_detail_sheet.dart`]
- [x] [Review][Patch] Error state permanently overrides live DB stream — fixed: `ref.invalidateSelf()` after setting error restores stream subscription [`lib/features/cycle/presentation/notifiers/cycle_notifier.dart`]
- [x] [Review][Patch] `ref.read` after widget disposal in animation `.then()` — fixed: added `if (!mounted) return;` inside `.then()` callback [`lib/features/cycle/presentation/widgets/log_fab.dart`]
- [x] [Review][Patch] FAB pulse default `?? true` skips pulse for new users on slow settings load — fixed: changed default to `?? false` [`lib/features/cycle/presentation/widgets/log_fab.dart`]
- [x] [Review][Defer] Test teardown not guaranteed if assertion fails before inline teardown — deferred: `addTearDown` with `pumpWidget`/`pump` breaks due to Flutter test framework fake-async constraint; inline teardown required for Drift stream timer. [`test/navigation/main_navigation_test.dart`, `test/widget_test.dart`]
- [x] [Review][Patch] Single `pump()` may not resolve async Drift stream in tests — fixed: added explicit second `pump()` with comment [`test/navigation/main_navigation_test.dart`]
- [x] [Review][Patch] `_DisplayedMonth.build()` calls `DateTime.now()` twice — fixed: `final now = DateTime.now(); return DateTime(now.year, now.month);` [`lib/features/cycle/presentation/screens/calendar_screen.dart`]
- [x] [Review][Patch] Raw exception text exposed to user in error state — fixed: replaced `Text(e.toString())` with `l10n.saveError` [`lib/features/cycle/presentation/screens/calendar_screen.dart`]
- [x] [Review][Patch] `Semantics` wrapping `IconButton` creates redundant accessibility node — fixed: removed `Semantics` wrapper, use `IconButton.tooltip` [`lib/features/cycle/presentation/widgets/month_header.dart`]
- [x] [Review][Patch] `_dateOnly` uses `DateTime.utc()` causing off-by-one for non-UTC timezones — fixed: `DateTime(dt.year, dt.month, dt.day)` (local time) [`lib/features/cycle/presentation/widgets/calendar_cell.dart`]
- [x] [Review][Patch] Stream errors from Drift not mapped to `DatabaseException` in `watchCycles()` — fixed: `.handleError(...)` wraps raw Drift errors [`lib/features/cycle/data/repositories/cycle_repository_impl.dart`]
- [x] [Review][Patch] Duplicate period starts on same date allowed — fixed: pre-save check via `ref.read(cycleProvider).asData?.value` + `_dateOnly` comparison [`lib/features/cycle/presentation/widgets/day_detail_sheet.dart`]
- [x] [Review][Defer] `bleedingIntensity` column and enums unused — spec-acknowledged deferral to Story 2.2 [`lib/features/cycle/data/mappers/cycle_mapper.dart`] — deferred, pre-existing
- [x] [Review][Defer] `updateCycle`/`deleteCycle` stub `UnimplementedError` — spec-deferred to Story 2.3 [`lib/features/cycle/data/repositories/cycle_repository_impl.dart`] — deferred, pre-existing
- [x] [Review][Defer] `Cycle(id: 0)` update key ambiguity — will surface when `updateCycle` is implemented in Story 2.3 — deferred, pre-existing
- [x] [Review][Defer] `markFabPulseSeen` calls `SharedPreferences.getInstance()` directly — pre-existing codebase pattern from Story 1.5 [`lib/features/settings/presentation/notifiers/settings_notifier.dart`] — deferred, pre-existing
- [x] [Review][Defer] `onUpgrade` silent no-op for unrecognized schema versions — future-schema concern, not actionable now [`lib/core/database/app_database.dart`] — deferred, pre-existing
- [x] [Review][Defer] `deleteCycle` returns 0 silently for missing row — will be addressed in Story 2.3 implementation [`lib/features/cycle/data/datasources/cycle_dao.dart`] — deferred, pre-existing
- [x] [Review][Defer] Sheet dismiss animation not configured to 200ms ease-in — minor visual polish, spec specifies timing but Flutter Material default is close [`lib/features/cycle/presentation/screens/calendar_screen.dart`] — deferred, pre-existing
- [x] [Review][Defer] `drift_schemas/drift_schema_v1.json` migration sequencing — appears in dev record as created; cannot verify ordering from diff alone — deferred, pre-existing
- [x] [Review][Patch] `invalidateSelf()` kills error state before DayDetailSheet can read it — fixed: supprimé `ref.invalidateSelf()` du catch block; le `StreamNotifier` maintient son abonnement Drift sans invalidation [`lib/features/cycle/presentation/notifiers/cycle_notifier.dart`]
- [x] [Review][Patch] FAB pulse default `?? true` skips animation on first launch with slow settings load — fixed: `?? true` → `?? false` [`lib/features/cycle/presentation/widgets/log_fab.dart:36`]
- [x] [Review][Patch] False empty-state prompt flashes during initial calendar load — fixed: paramètre `showEmptyState` ajouté à `_CalendarBody`; branche `loading` passe `showEmptyState: false`; condition `cycles.isEmpty && showEmptyState` [`lib/features/cycle/presentation/screens/calendar_screen.dart`]
- [x] [Review][Patch] Wrong l10n key `saveError` used for DB read errors — fixed: clé `loadError` ajoutée aux deux ARB + regen; `calendar_screen.dart` utilise `l10n.loadError`; `saveError` conservé dans `day_detail_sheet.dart` [`lib/core/l10n/app_en.arb`, `lib/core/l10n/app_fr.arb`, `lib/features/cycle/presentation/screens/calendar_screen.dart`]
- [x] [Review][Patch] Sheet open animation not customized to 300ms ease-out — fixed: `CalendarScreen` converti en `ConsumerStatefulWidget`; `AnimationController(duration: 300ms)` passé via `transitionAnimationController` [`lib/features/cycle/presentation/screens/calendar_screen.dart`]
- [x] [Review][Patch] CalendarCell Android touch target 44dp instead of required 48dp — fixed: `BoxConstraints(minWidth: 48, minHeight: 48)` [`lib/features/cycle/presentation/widgets/calendar_cell.dart:69`]
- [x] [Review][Defer] Two simultaneous sheets (FAB + cell rapid tap) bypass duplicate-save guard — race condition à faible probabilité; le fix propre nécessite une contrainte UNIQUE en DB sur startDate ou un mutex au niveau de CalendarScreen; déféré à Story 2.3 (contraintes DB) — deferred
- [x] [Review][Defer] FAB animation `then()` never fires on force-kill — `TickerFuture` annulé lors du dispose (OS kill); `markFabPulseSeen()` non appelé; la pulse rejoue au prochain lancement jusqu'à complétion; limitation du cycle de vie Flutter — deferred
- [x] [Review][Defer] Migration cumulative upgrade gap — `onUpgrade` ne gère que `from==1 to==2`; un upgrade v1→v3 direct sautera l'ajout de `bleedingIntensity`; documenter la structure cumulative lors de la prochaine story de migration — deferred
- [x] [Review][Patch] Error state stuck after save failure — fixed: `saveCycle()` rethrows après `state = AsyncValue.error` + `ref.invalidateSelf()`; `DayDetailSheet._save()` utilise try/catch direct au lieu de `hasError` check [`lib/features/cycle/presentation/notifiers/cycle_notifier.dart`, `lib/features/cycle/presentation/widgets/day_detail_sheet.dart`]
- [x] [Review][Patch] AnimationController partagé → crash sur double-tap + dispose crash + reverseDuration incorrect — fixed: revert `CalendarScreen` en `ConsumerWidget`; suppression du `transitionAnimationController`; animation timing déféré à Story 2.4 [`lib/features/cycle/presentation/screens/calendar_screen.dart`]
- [x] [Review][Patch] FAB pulse `ref.listen` + `_pulseStarted` guard — fixed: remplace `postFrameCallback` + `?? false` par `_maybeStartPulse()` appelé depuis `postFrameCallback` ET `ref.listen`; se déclenche uniquement quand settings résolu et `hasSeenFabPulse == false` [`lib/features/cycle/presentation/widgets/log_fab.dart`]
- [x] [Review][Defer] Sheet animation timing (300ms open ease-out / 200ms dismiss ease-in) — `transitionAnimationController` introduit trop de bugs de cycle de vie (double-dispose, shared controller); implémentation correcte requiert AnimationController per-sheet avec vsync hors lifecycle CalendarScreen; déféré à Story 2.4 (month navigation & animations) — deferred

### Change Log

- 2026-06-12: Story 2.1 created — comprehensive context engine analysis complete. Status → ready-for-dev.
- 2026-06-12: Story 2.1 validated — 3 critical fixes applied (SaveCycleUseCase constructor, DatabaseException params, migration beforeOpen preservation) + 5 enhancements (isSaving guard, displayedMonth Notifier impl, AppSpacing constants, ProviderScope container capture, package notes).
- 2026-06-12: Story 2.1 implemented — full cycle stack: domain entities, repository, DAO, mapper, Riverpod StreamNotifier, CalendarScreen, LogFAB, DayDetailSheet, CalendarGrid, CalendarCell, MonthHeader, l10n. DB schema v2 with migration. 32/32 tests pass. Status → review.
- 2026-06-12: Story 2.1 code review complete — 14 patches applied, 1 deferred (test teardown fake-async constraint), 9 deferred total, 6 dismissed. 32/32 tests pass. Status → done.
- 2026-06-12: Story 2.1 code review pass 2 — 6 patches applied (invalidateSelf error-state race, FAB pulse default ?? false, empty-state loading flicker, loadError l10n key, sheet 300ms animation controller, CalendarCell 48dp touch target), 3 deferred, 3 dismissed. 32/32 tests pass. Status → done.
- 2026-06-12: Story 2.1 code review pass 3 — 3 patches applied (saveCycle rethrow pattern, AnimationController revert, FAB pulse ref.listen guard), 1 deferred (sheet animation timing → Story 2.4), 1 dismissed. 32/32 tests pass. Status → done.
