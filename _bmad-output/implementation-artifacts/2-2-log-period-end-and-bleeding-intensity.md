---
baseline_commit: 5c2e553
---

# Story 2.2: Log Period End & Bleeding Intensity

Status: in-progress
<!-- 3rd review pass: 1 new patch, 0 defer, 7 dismissed — 2 patches open total (incl. 1 from 2nd pass) -->

## Story

As a user,
I want to log when my period ends and record the bleeding intensity for each day,
so that I have a complete cycle record that enables accurate predictions.

## Acceptance Criteria

1. When opening the DayDetailSheet for any date, a "Period end" toggle appears below "Period start" in the Cycle section.
2. The "Period end" toggle is **disabled and annotated** (small hint text below: "Set a period start first") until a period start is active — either pre-populated from an existing cycle that contains the date, or toggled ON in the current session.
3. After "Period start" becomes active (existing cycle found OR user just toggled it), a bleeding intensity row of **4 pill-shaped chips** appears: Spotting / Light / Medium / Heavy. Only one chip is selectable at a time; selected chip fills with `colorScheme.primary`, unselected uses `OutlinedButton` style.
4. Tapping "Save" with `_periodEndSelected = true` persists `endDate` on the `Cycle` entity via `UpdateCycleUseCase → ICycleRepository → CycleDAO`.
5. If `endDate` (= `widget.date`) is before the existing cycle's `startDate`, an inline validation message appears: "End date must be on or after start date." and save is blocked.
6. `AppHaptics.successPattern()` fires the **first time** a complete cycle (with endDate) is saved; `AppHaptics.mediumImpact()` fires for all subsequent saves.
7. A partial cycle (start only, no end) remains valid; the calendar continues to show menstruation tint from start date to today.
8. `bleedingIntensity` is added to the `Cycle` domain entity, mapped in `CycleMapper`, and included in both `SaveCycleUseCase` (new cycles) and `UpdateCycleUseCase` (existing cycles).
9. `CalendarCell` renders a **bleeding intensity dot** bottom-center when a cycle with `bleedingIntensity` contains that date: spotting=4dp, light=6dp, medium=8dp, heavy=10dp; color = `AppColors.phaseMenstruation`.
10. All new user-visible strings added to `lib/core/l10n/app_en.arb` and `lib/core/l10n/app_fr.arb`.
11. `test/features/cycle/domain/use_cases/update_cycle_use_case_test.dart` verifies `UpdateCycleUseCase` with mocked `ICycleRepository` (mocktail).

## Tasks / Subtasks

- [x] Task 1: Extend Cycle entity (AC: #3, #8)
  - [x] UPDATE `lib/features/cycle/domain/entities/cycle.dart` — add `bleedingIntensity: BleedingIntensity?` field; import `bleeding_intensity.dart`; update `copyWith()`, `==`, `hashCode`

- [x] Task 2: Create UpdateCycleUseCase (AC: #4)
  - [x] CREATE `lib/features/cycle/domain/use_cases/update_cycle_use_case.dart` — `UpdateCycleUseCase.execute(Cycle)` → `_repo.updateCycle(cycle)`

- [x] Task 3: Extend data layer — mapper, DAO, repository (AC: #4, #8)
  - [x] UPDATE `lib/features/cycle/data/mappers/cycle_mapper.dart`:
    - `toDomain()`: map `data.bleedingIntensity` TEXT → `BleedingIntensity.values.byName()` (nullable)
    - `toInsertCompanion()`: add `bleedingIntensity: Value(cycle.bleedingIntensity?.name)`
    - ADD `toUpdateFields(Cycle)` → `CyclesCompanion` with `endDate`, `bleedingIntensity`, `updatedAt` (partial update — no `createdAt`)
  - [x] UPDATE `lib/features/cycle/data/datasources/cycle_dao.dart`:
    - Change `updateCycle()` from `replace()` to `write()` approach (see Dev Notes — preserves `created_at`)
  - [x] UPDATE `lib/features/cycle/data/repositories/cycle_repository_impl.dart`:
    - Implement `updateCycle(Cycle cycle)` using `_dao.updateCycle(cycle.id, CycleMapper.toUpdateFields(cycle))`
    - Remove `UnimplementedError`; add `try/catch → DatabaseException`

- [x] Task 4: Extend Riverpod providers (AC: #4)
  - [x] UPDATE `lib/features/cycle/presentation/notifiers/cycle_notifier.dart`:
    - Add `updateCycleUseCaseProvider`
    - Add `updateCycle(Cycle cycle)` action to `CycleNotifier` (same error pattern as `saveCycle`)
  - [x] Run `dart run build_runner build --delete-conflicting-outputs` and commit `cycle_notifier.g.dart`

- [x] Task 5: Extend DayDetailSheet (AC: #1–#7)
  - [x] Add import: `import '../../domain/entities/bleeding_intensity.dart';` to `day_detail_sheet.dart`
  - [x] Fix `_dateOnly` to use `.toLocal()`: `DateTime(dt.toLocal().year, dt.toLocal().month, dt.toLocal().day)` — matches `CalendarCell._dateOnly` (see Dev Notes — timezone critical)
  - [x] Add local state: `_periodEndSelected`, `_bleedingIntensity`, `_existingCycle`, `_initialized`, `_showEndDateError`
  - [x] Add `_initFromCycles(List<Cycle>)` — pre-populates from existing cycle for the cell date
  - [x] Add `_PeriodEndToggle` widget (disabled + hint text when period start not active)
  - [x] Add `_BleedingIntensityRow` widget (4 pill chips, visible when `_periodStartSelected`)
  - [x] Add `_showEndDateError` inline message (below intensity row; `AppColors.error` text)
  - [x] Update `_save()`: new vs existing cycle flow, UpdateCycleUseCase, validation, correct haptic

- [x] Task 6: Extend CalendarCell (AC: #9)
  - [x] Replace `_isInCycle` + `_bleedingIntensityForDate` with single `_cycleForDate(DateTime) → Cycle?` (see Dev Notes — single-pass consolidation)
  - [x] Add bleeding intensity dot via `Stack` — dot positioned bottom-center; dot size varies by intensity
  - [x] Update semantic label to include bleeding detail

- [x] Task 7: Localisation (AC: #10)
  - [x] Add new strings to `lib/core/l10n/app_en.arb`
  - [x] Add new strings to `lib/core/l10n/app_fr.arb`
  - [x] Run `flutter gen-l10n` and confirm zero errors

- [x] Task 8: Tests (AC: #11)
  - [x] CREATE `test/features/cycle/domain/use_cases/update_cycle_use_case_test.dart`
  - [x] Run `flutter test` — confirm all pass (currently 32 tests)

## Dev Notes

### Critical: Files This Story Touches

**UPDATE (existing):**
- `lib/features/cycle/domain/entities/cycle.dart` — add `bleedingIntensity` field
- `lib/features/cycle/data/mappers/cycle_mapper.dart` — map bleedingIntensity; add `toUpdateFields()`
- `lib/features/cycle/data/datasources/cycle_dao.dart` — change `updateCycle()` signature to use `write()`
- `lib/features/cycle/data/repositories/cycle_repository_impl.dart` — implement `updateCycle()`
- `lib/features/cycle/presentation/notifiers/cycle_notifier.dart` — add `updateCycleUseCaseProvider`, `updateCycle()` action
- `lib/features/cycle/presentation/notifiers/cycle_notifier.g.dart` — regenerated
- `lib/features/cycle/presentation/widgets/day_detail_sheet.dart` — major update
- `lib/features/cycle/presentation/widgets/calendar_cell.dart` — add bleeding dot
- `lib/core/l10n/app_en.arb` — add new strings
- `lib/core/l10n/app_fr.arb` — add new strings
- `lib/core/l10n/app_localizations*.dart` — regenerated by `flutter gen-l10n`

**CREATE NEW:**
```
lib/features/cycle/domain/use_cases/update_cycle_use_case.dart
test/features/cycle/domain/use_cases/update_cycle_use_case_test.dart
```

**DO NOT TOUCH:**
- `lib/core/database/app_database.dart` — no schema changes in this story; `bleeding_intensity` column already exists (added in Story 2.1, schema v2)
- `lib/features/cycle/domain/repositories/i_cycle_repository.dart` — `updateCycle(Cycle)` already declared
- `lib/features/cycle/domain/entities/bleeding_intensity.dart` — enum already complete: `spotting / light / medium / heavy`
- `lib/features/cycle/data/datasources/cycle_dao.dart` method `watchCycles()`, `insertCycle()`, `deleteCycle()` — only `updateCycle()` changes
- `lib/features/cycle/presentation/screens/calendar_screen.dart` — NO changes (sheet-open logic unchanged)
- `lib/features/cycle/presentation/widgets/calendar_grid.dart` — NO changes (CalendarCell receives full cycles list, nothing changes here)

---

### Cycle Entity Extension

The `Cycle` entity does NOT currently have `bleedingIntensity`. Story 2.1 explicitly deferred it. Add the field:

```dart
// lib/features/cycle/domain/entities/cycle.dart
import 'bleeding_intensity.dart';

class Cycle {
  final int id;
  final DateTime startDate;
  final DateTime? endDate;
  final BleedingIntensity? bleedingIntensity;  // ← ADD

  const Cycle({
    required this.id,
    required this.startDate,
    this.endDate,
    this.bleedingIntensity,  // ← ADD
  });

  Cycle copyWith({
    int? id,
    DateTime? startDate,
    DateTime? endDate,
    BleedingIntensity? bleedingIntensity,  // ← ADD
  }) => Cycle(
    id: id ?? this.id,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    bleedingIntensity: bleedingIntensity ?? this.bleedingIntensity,  // ← ADD
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cycle &&
          other.id == id &&
          other.startDate == startDate &&
          other.endDate == endDate &&
          other.bleedingIntensity == bleedingIntensity);  // ← ADD

  @override
  int get hashCode => Object.hash(id, startDate, endDate, bleedingIntensity);  // ← ADD
}
```

**IMPORTANT — `copyWith` null clearing limitation:** `copyWith(bleedingIntensity: null)` keeps existing value (it's `?? this.bleedingIntensity`). In `_save()`, always construct `Cycle(...)` explicitly instead of using `copyWith` — that way `bleedingIntensity: null` is explicit and correct.

---

### UpdateCycleUseCase

```dart
// lib/features/cycle/domain/use_cases/update_cycle_use_case.dart
import '../entities/cycle.dart';
import '../repositories/i_cycle_repository.dart';

class UpdateCycleUseCase {
  const UpdateCycleUseCase({required ICycleRepository repo}) : _repo = repo;
  final ICycleRepository _repo;

  Future<void> execute(Cycle cycle) => _repo.updateCycle(cycle);
}
```

---

### CycleMapper — Extended

```dart
// lib/features/cycle/data/mappers/cycle_mapper.dart
import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/bleeding_intensity.dart';
import '../../domain/entities/cycle.dart';

class CycleMapper {
  static Cycle toDomain(CycleData data) => Cycle(
    id: data.id,
    startDate: data.startDate,
    endDate: data.endDate,
    bleedingIntensity: data.bleedingIntensity != null
        ? BleedingIntensity.values.byName(data.bleedingIntensity!)
        : null,
  );

  static CyclesCompanion toInsertCompanion(Cycle cycle) {
    final now = DateTime.now();
    return CyclesCompanion.insert(
      startDate: cycle.startDate,
      endDate: Value(cycle.endDate),
      bleedingIntensity: Value(cycle.bleedingIntensity?.name),
      createdAt: now,
      updatedAt: now,
    );
  }

  // Partial update: only fields that Story 2.2 can change; never touches createdAt
  static CyclesCompanion toUpdateFields(Cycle cycle) {
    return CyclesCompanion(
      endDate: Value(cycle.endDate),
      bleedingIntensity: Value(cycle.bleedingIntensity?.name),
      updatedAt: Value(DateTime.now()),
    );
  }
}
```

**WHY `toUpdateFields` uses `CyclesCompanion(...)` not `CyclesCompanion.insert(...)`:**
The `insert` constructor requires all non-nullable fields including `createdAt`. For partial updates, `CyclesCompanion(...)` with only the changed fields + `updatedAt` is correct when paired with the `write()` DAO method.

---

### CycleDAO — Change `updateCycle` to `write()`

The **existing** DAO method uses `replace()`, which is a full-row replacement requiring ALL non-nullable fields including `created_at`. The `Cycle` domain entity does not carry `createdAt`, so `replace()` would lose or default that field.

**Change** `updateCycle()` to use `write()` (partial update — only updates specified fields):

```dart
// lib/features/cycle/data/datasources/cycle_dao.dart
// CHANGE from:
Future<bool> updateCycle(CyclesCompanion companion) =>
    update(cycles).replace(companion);

// CHANGE to:
Future<int> updateCycle(int id, CyclesCompanion fields) =>
    (update(cycles)..where((t) => t.id.equals(id))).write(fields);
```

This signature change is safe: `updateCycle` was not called by any code (the repository threw `UnimplementedError`). No other files reference this DAO method directly.

---

### CycleRepositoryImpl — Implement `updateCycle`

```dart
@override
Future<void> updateCycle(Cycle cycle) async {
  try {
    await _dao.updateCycle(cycle.id, CycleMapper.toUpdateFields(cycle));
  } on Exception catch (e, st) {
    throw DatabaseException(e.toString(), cause: e, stackTrace: st);
  }
}
```

Remove the `UnimplementedError` throw.

---

### CycleNotifier — Add `updateCycle` Action

```dart
// lib/features/cycle/presentation/notifiers/cycle_notifier.dart
// ADD at top:
import '../../domain/use_cases/update_cycle_use_case.dart';

// ADD provider (after saveCycleUseCaseProvider):
@riverpod
UpdateCycleUseCase updateCycleUseCase(Ref ref) =>
    UpdateCycleUseCase(repo: ref.watch(cycleRepositoryProvider));

// ADD action inside CycleNotifier class:
Future<void> updateCycle(Cycle cycle) async {
  try {
    await ref.read(updateCycleUseCaseProvider).execute(cycle);
  } catch (e, st) {
    state = AsyncValue.error(e, st);
    ref.invalidateSelf(); // recover calendar stream
    rethrow; // let caller handle error display
  }
}
```

Generated provider names (Riverpod 3):
- `updateCycleUseCaseProvider` (function provider)
- `cycleProvider` (unchanged — `CycleNotifier` → `cycleProvider`)

Run `dart run build_runner build --delete-conflicting-outputs` after this change.

---

### DayDetailSheet — Complete Rewrite Logic

This is the most significant change. The sheet now has two modes:

**Mode A — Create mode** (no existing cycle found for `widget.date`):
- "Period start" toggle starts unchecked
- "Period end" toggle disabled + hint text until "Period start" is toggled
- Save → `CycleNotifier.saveCycle(Cycle(id: 0, startDate: widget.date, endDate: ..., bleedingIntensity: ...))`

**Mode B — Update mode** (existing partial or complete cycle contains `widget.date`):
- "Period start" pre-filled as active (already started)
- "Period end" enabled and pre-filled if cycle already has endDate
- `bleedingIntensity` pre-filled if already set
- Save → `CycleNotifier.updateCycle(Cycle(id: existing.id, startDate: existing.startDate, endDate: ..., bleedingIntensity: ...))`

**Update mode — Period Start toggle**: In Update mode, `_periodStartSelected` starts as `true`. The Period Start toggle is still interactive (same `_PeriodStartToggle` widget), so a user could tap it off, making Save silently disabled. For Story 2.2 scope this is acceptable — the full Edit/Delete UX (Story 2.3) will replace this flow with an explicit "Edit entry" path. Pass `null` for `onTap` on `_PeriodStartToggle` when `_existingCycle != null` to disable it cleanly and avoid confusion:
```dart
_PeriodStartToggle(
  selected: _periodStartSelected,
  label: l10n.periodStart,
  onTap: _existingCycle != null
      ? null  // locked in Update mode; editing via Story 2.3 flow
      : () => setState(() => _periodStartSelected = !_periodStartSelected),
),
```

#### State Variables

```dart
class _DayDetailSheetState extends ConsumerState<DayDetailSheet> {
  Cycle? _existingCycle;          // null = create mode; non-null = update mode
  bool _periodStartSelected = false;
  bool _periodEndSelected = false;
  BleedingIntensity? _bleedingIntensity;
  bool _isSaving = false;
  bool _initialized = false;       // prevent re-initialization on rebuild
  bool _showEndDateError = false;  // inline validation message
```

#### Initialization from Existing Cycles

```dart
static DateTime _dateOnly(DateTime dt) =>
    DateTime(dt.toLocal().year, dt.toLocal().month, dt.toLocal().day);

Cycle? _findCycleForDate(List<Cycle> cycles) {
  final d = _dateOnly(widget.date);
  for (final cycle in cycles) {
    final start = _dateOnly(cycle.startDate);
    final end = _dateOnly(cycle.endDate ?? DateTime.now());
    if (!d.isBefore(start) && !d.isAfter(end)) return cycle;
  }
  return null;
}

void _initFromCycles(List<Cycle> cycles) {
  if (_initialized || !mounted) return;
  final existing = _findCycleForDate(cycles);
  setState(() {
    _initialized = true;
    _existingCycle = existing;
    if (existing != null) {
      _periodStartSelected = true;
      _periodEndSelected = existing.endDate != null;
      _bleedingIntensity = existing.bleedingIntensity;
    }
  });
}

@override
void initState() {
  super.initState();
  // Try synchronous init (cycles are usually loaded from the parent CalendarScreen)
  final cycles = ref.read(cycleProvider).asData?.value;
  if (cycles != null) {
    _initialized = true;
    final existing = _findCycleForDate(cycles);
    _existingCycle = existing;
    if (existing != null) {
      _periodStartSelected = true;
      _periodEndSelected = existing.endDate != null;
      _bleedingIntensity = existing.bleedingIntensity;
    }
  }
}
```

In `build()`, add a `ref.listen` fallback for the edge case where cycles aren't loaded yet in `initState`:

```dart
// In build():
ref.listen<AsyncValue<List<Cycle>>>(cycleProvider, (_, next) {
  next.whenData(_initFromCycles);  // no-op if _initialized == true
});
```

#### Save Method

```dart
Future<void> _save() async {
  if (!_periodStartSelected || _isSaving) return;

  // Validate end date (defensive check — unlikely to fail with current UI)
  if (_periodEndSelected && _existingCycle != null) {
    final startDate = _dateOnly(_existingCycle!.startDate);
    final endDate = _dateOnly(widget.date);
    if (endDate.isBefore(startDate)) {
      setState(() => _showEndDateError = true);
      return;
    }
  }

  // Calculate BEFORE save (cycleProvider will update after save).
  // Known acceptable limitation: if two sheets were somehow open at the same time
  // (not possible with current single-sheet UX), both could claim successPattern.
  // Edge case: if cycleProvider is loading (not .asData), ?? [] defaults to false →
  // successPattern fires, which is the better UX failure mode.
  final isFirstComplete = _periodEndSelected &&
      !(ref.read(cycleProvider).asData?.value ?? []).any((c) => c.endDate != null);

  setState(() { _isSaving = true; _showEndDateError = false; });

  try {
    if (_existingCycle != null) {
      // UPDATE existing cycle
      final updated = Cycle(
        id: _existingCycle!.id,
        startDate: _existingCycle!.startDate,
        endDate: _periodEndSelected ? widget.date : null,
        bleedingIntensity: _bleedingIntensity,
      );
      await ref.read(cycleProvider.notifier).updateCycle(updated);
    } else {
      // CREATE new cycle (check for duplicate start date)
      final cycles = ref.read(cycleProvider).asData?.value ?? [];
      final targetDate = _dateOnly(widget.date);
      if (cycles.any((c) => _dateOnly(c.startDate) == targetDate)) {
        if (mounted) Navigator.of(context).pop();
        return;
      }
      final cycle = Cycle(
        id: 0,
        startDate: widget.date,
        endDate: _periodEndSelected ? widget.date : null,
        bleedingIntensity: _bleedingIntensity,
      );
      await ref.read(cycleProvider.notifier).saveCycle(cycle);
    }

    // Haptic
    if (!mounted) return;
    await (isFirstComplete ? AppHaptics.successPattern() : AppHaptics.mediumImpact());
    if (mounted) Navigator.of(context).pop();
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).saveError)),
    );
  } finally {
    if (mounted) setState(() => _isSaving = false);
  }
}
```

#### Widget Tree Structure (updated)

The Cycle section in `SingleChildScrollView` now contains:

```
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(l10n.cycleSection, style: titleMedium),
    const SizedBox(height: AppSpacing.componentGap),

    // Period start toggle (unchanged from Story 2.1)
    _PeriodStartToggle(selected: _periodStartSelected, ...),
    const SizedBox(height: AppSpacing.denseGap),

    // Period end toggle (NEW)
    _PeriodEndToggle(
      selected: _periodEndSelected,
      enabled: _periodStartSelected,
      label: l10n.periodEnd,
      disabledHint: l10n.periodEndDisabledHint,
      onTap: _periodStartSelected
          ? () => setState(() {
                _periodEndSelected = !_periodEndSelected;
                _showEndDateError = false;
              })
          : null,
    ),

    // Bleeding intensity chips (NEW — visible when period start active)
    if (_periodStartSelected) ...[
      const SizedBox(height: AppSpacing.componentGap),
      _BleedingIntensityRow(
        selected: _bleedingIntensity,
        onSelect: (intensity) => setState(() => _bleedingIntensity = intensity),
      ),
    ],

    // End date validation error (NEW)
    if (_showEndDateError) ...[
      const SizedBox(height: AppSpacing.denseGap),
      Text(
        l10n.endDateBeforeStartError,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.error,
        ),
      ),
    ],
  ],
)
```

#### `_PeriodEndToggle` Widget

Same visual as `_PeriodStartToggle` but supports a disabled state with hint:

```dart
class _PeriodEndToggle extends StatelessWidget {
  const _PeriodEndToggle({
    required this.selected,
    required this.enabled,
    required this.label,
    required this.disabledHint,
    required this.onTap,
  });

  final bool selected;
  final bool enabled;
  final String label;
  final String disabledHint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: label,
          selected: selected,
          enabled: enabled,
          child: selected
              ? FilledButton(onPressed: onTap, child: Text(label))
              : OutlinedButton(
                  onPressed: onTap,  // null = disabled (Flutter auto-grays it)
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: enabled ? colorScheme.outline : colorScheme.outline.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(label),
                ),
        ),
        if (!enabled)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              disabledHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.neutral500,
              ),
            ),
          ),
      ],
    );
  }
}
```

#### `_BleedingIntensityRow` Widget

```dart
class _BleedingIntensityRow extends StatelessWidget {
  const _BleedingIntensityRow({required this.selected, required this.onSelect});

  final BleedingIntensity? selected;
  final ValueChanged<BleedingIntensity?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: AppSpacing.denseGap,
      children: BleedingIntensity.values.map((intensity) {
        final isSelected = selected == intensity;
        final label = _intensityLabel(intensity, l10n);
        return Semantics(
          label: '$label — ${isSelected ? 'selected' : 'not selected'}',
          button: true,
          child: isSelected
              ? FilledButton(
                  style: FilledButton.styleFrom(
                    shape: const StadiumBorder(),
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => onSelect(null),  // tap again to deselect
                  child: Text(label),
                )
              : OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: const StadiumBorder(),
                    side: BorderSide(color: colorScheme.outline),
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => onSelect(intensity),
                  child: Text(label),
                ),
        );
      }).toList(),
    );
  }

  static String _intensityLabel(BleedingIntensity intensity, AppLocalizations l10n) {
    return switch (intensity) {
      BleedingIntensity.spotting => l10n.bleedingSpotting,
      BleedingIntensity.light => l10n.bleedingLight,
      BleedingIntensity.medium => l10n.bleedingMedium,
      BleedingIntensity.heavy => l10n.bleedingHeavy,
    };
  }
}
```

**Pill shape:** `StadiumBorder()` is `AppRadius.pill` (9999dp). Use `FilledButton` / `OutlinedButton` with `shape: const StadiumBorder()`. Use `visualDensity: VisualDensity.compact` to keep chips small.

**Deselect behavior:** tapping the currently-selected chip calls `onSelect(null)`, clearing the selection. This is intentional — user may want to leave intensity unset.

**Save button:** Save is enabled when `_periodStartSelected` is true (regardless of whether end date or intensity are selected). `bleedingIntensity` and `endDate` are both optional — the period end itself is not required to save.

---

### CalendarCell — Bleeding Intensity Dot

The existing `CalendarCell` renders the day number centered. Replace the existing `_isInCycle` method with a single `_cycleForDate` method that returns `Cycle?` — this covers both the in-cycle check and the bleeding intensity lookup in one pass, halving iterations per cell:

```dart
// lib/features/cycle/presentation/widgets/calendar_cell.dart

// REPLACE _isInCycle with _cycleForDate (single-pass consolidation):
Cycle? _cycleForDate(DateTime date) {
  final d = _dateOnly(date);
  for (final cycle in cycles) {
    final start = _dateOnly(cycle.startDate);
    final end = _dateOnly(cycle.endDate ?? DateTime.now());
    if (!d.isBefore(start) && !d.isAfter(end)) return cycle;
  }
  return null;
}

static double _dotSize(BleedingIntensity intensity) => switch (intensity) {
  BleedingIntensity.spotting => 4,
  BleedingIntensity.light => 6,
  BleedingIntensity.medium => 8,
  BleedingIntensity.heavy => 10,
};
```

In `build()`, compute dot state (replaces `isInCycle = _isInCycle(date)`):
```dart
final cycleForDate = _cycleForDate(date);
final isInCycle = cycleForDate != null;
final bleedingIntensity = cycleForDate?.bleedingIntensity;
```

Change the `Container`'s `child` from `Center(child: Text(...))` to a `Stack`:

```dart
child: Stack(
  alignment: Alignment.center,
  children: [
    Center(
      child: Text(
        dayLabel,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: isToday ? colorScheme.primary : colorScheme.onSurface,
          fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    ),
    if (bleedingIntensity != null)
      Positioned(
        bottom: 3,
        child: Container(
          width: _dotSize(bleedingIntensity),
          height: _dotSize(bleedingIntensity),
          decoration: const BoxDecoration(
            color: AppColors.phaseMenstruation,
            shape: BoxShape.circle,
          ),
        ),
      ),
  ],
),
```

Also update the semantic label to include bleeding detail:
```dart
final bleedingDetail = bleedingIntensity != null
    ? ', ${_intensitySemanticLabel(bleedingIntensity, l10n)}'
    : '';
final semanticLabel =
    '$weekdayName, $monthDayName — '
    '${isInCycle ? l10n.menstruationPhaseLabel : l10n.noDataLogged}'
    '$bleedingDetail';

static String _intensitySemanticLabel(BleedingIntensity intensity, AppLocalizations l10n) {
  return switch (intensity) {
    BleedingIntensity.spotting => l10n.bleedingSpotting,
    BleedingIntensity.light => l10n.bleedingLight,
    BleedingIntensity.medium => l10n.bleedingMedium,
    BleedingIntensity.heavy => l10n.bleedingHeavy,
  };
}
```

**Import `BleedingIntensity`** in calendar_cell.dart:
```dart
import '../../domain/entities/bleeding_intensity.dart';
```

---

### Localisation Strings

**`lib/core/l10n/app_en.arb`** — add before closing `}`:
```json
  "periodEnd": "Period end",
  "periodEndDisabledHint": "Set a period start first",
  "bleedingSpotting": "Spotting",
  "bleedingLight": "Light",
  "bleedingMedium": "Medium",
  "bleedingHeavy": "Heavy",
  "endDateBeforeStartError": "End date must be on or after start date."
```

**`lib/core/l10n/app_fr.arb`** — add before closing `}`:
```json
  "periodEnd": "Fin des règles",
  "periodEndDisabledHint": "Commencez par définir un début de règles",
  "bleedingSpotting": "Spotting",
  "bleedingLight": "Légères",
  "bleedingMedium": "Moyennes",
  "bleedingHeavy": "Abondantes",
  "endDateBeforeStartError": "La date de fin doit être identique ou postérieure à la date de début."
```

Run `flutter gen-l10n` after editing both ARB files.

---

### Test — UpdateCycleUseCase

Exact same structure as the existing `save_cycle_use_case_test.dart`:

```dart
// test/features/cycle/domain/use_cases/update_cycle_use_case_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:period_tracker/features/cycle/domain/entities/bleeding_intensity.dart';
import 'package:period_tracker/features/cycle/domain/entities/cycle.dart';
import 'package:period_tracker/features/cycle/domain/repositories/i_cycle_repository.dart';
import 'package:period_tracker/features/cycle/domain/use_cases/update_cycle_use_case.dart';

class _MockCycleRepository extends Mock implements ICycleRepository {}

void main() {
  late _MockCycleRepository mockRepo;
  late UpdateCycleUseCase useCase;

  setUp(() {
    mockRepo = _MockCycleRepository();
    useCase = UpdateCycleUseCase(repo: mockRepo);
  });

  test('delegates to repository.updateCycle', () async {
    final cycle = Cycle(
      id: 1,
      startDate: DateTime.utc(2026, 6, 10),
      endDate: DateTime.utc(2026, 6, 15),
      bleedingIntensity: BleedingIntensity.light,
    );
    when(() => mockRepo.updateCycle(cycle)).thenAnswer((_) async {});

    await useCase.execute(cycle);

    verify(() => mockRepo.updateCycle(cycle)).called(1);
  });
}
```

**Zero Flutter imports** in the test (uses `flutter_test` which re-exports `test`, acceptable — domain entities are pure Dart).

---

### Deferred Items from Story 2.1 — Now Actionable

The following Story 2.1 deferrals are addressed in this story:

| Deferred Item | Story 2.1 Location | Story 2.2 Resolution |
|---|---|---|
| `bleedingIntensity` column unused | `cycle_mapper.dart` | Now mapped in `toDomain()`, `toInsertCompanion()`, `toUpdateFields()` |
| `updateCycle` stub UnimplementedError | `cycle_repository_impl.dart` | Now fully implemented |

---

### Architecture Compliance Checklist

- [ ] `DayDetailSheet._dateOnly` uses `DateTime(dt.toLocal().year, dt.toLocal().month, dt.toLocal().day)` — matches `CalendarCell._dateOnly` exactly (`DateTimeAsIntConverter` returns `isUtc: true` DateTimes; without `.toLocal()`, cycle lookups fail in UTC+ timezones near midnight)
- [ ] `domain/` files have zero `flutter/`, `drift`, `sqlite3` imports (check `update_cycle_use_case.dart`)
- [ ] `Cycle` entity uses `BleedingIntensity?` — nullable; `null` = intensity not logged
- [ ] `bleedingIntensity` stored as `TEXT` (enum `.name`) — NOT integer, NOT boolean in DB
- [ ] `CycleMapper` is the only translation point between `CycleData ↔ Cycle`
- [ ] `CycleMapper.toUpdateFields()` uses `Value(...)` for nullable fields (allows clearing to null)
- [ ] DAO's new `updateCycle(int id, CyclesCompanion fields)` uses `write()` — never `replace()`
- [ ] `updateCycle` in `CycleNotifier` follows `state = AsyncValue.error` + `ref.invalidateSelf()` + `rethrow` pattern (matches `saveCycle`)
- [ ] `isFirstComplete` calculated BEFORE the save call (cycleProvider state may change after await)
- [ ] `ref.watch()` only inside `build()` — `ref.read()` only inside action methods and `initState`
- [ ] `ref.listen()` in `build()` for cycles initialization fallback (non-rendering listener)
- [ ] No loading spinner for local writes (`_isSaving` gates the button but calendar updates instantly)
- [ ] Pill chip shape = `StadiumBorder()` (AppRadius.pill = 9999dp)
- [ ] Phase tint in dark mode: `AppColors.phaseMenstruation.withValues(alpha: 0.15)` — unchanged from Story 2.1
- [ ] Bleeding intensity dot color = `AppColors.phaseMenstruation` (same as phase color, not tint token)
- [ ] Semantic labels localized: chip labels use `l10n.bleeding*` keys; "selected"/"not selected" states announced
- [ ] All new strings in both ARB files; `flutter gen-l10n` run before testing
- [ ] `.g.dart` files committed after build_runner run
- [ ] `flutter analyze` passes with zero errors

---

### Previous Story Learnings Applied (from Story 2.1 reviews)

- **`UncontrolledProviderScope(container: container)` in `showModalBottomSheet`**: already in place in `CalendarScreen._openDayDetailSheet()` — do NOT change it. `ProviderScope(parent:)` was removed in Riverpod 3.
- **`ref.invalidateSelf()` in notifier catch block**: The final Story 2.1 review established: `state = AsyncValue.error(e, st)` + `ref.invalidateSelf()` + `rethrow`. Use the SAME pattern for `updateCycle()`.
- **`_dateOnly` MUST call `.toLocal()` first — CRITICAL**: `DateTimeAsIntConverter.fromSql()` uses `isUtc: true`, so ALL Drift DateTimes are UTC. `CalendarCell._dateOnly` correctly calls `dt.toLocal()` before extracting year/month/day. The existing Story 2.1 `DayDetailSheet._dateOnly` does NOT — it uses `DateTime(dt.year, dt.month, dt.day)` which reads UTC components, producing the wrong local date for users in non-UTC timezones near midnight (e.g. UTC+5:30: a cycle saved at 23:00 local appears as the previous UTC day). **Fix `_dateOnly` in `DayDetailSheet` to match `CalendarCell` exactly**: `DateTime(dt.toLocal().year, dt.toLocal().month, dt.toLocal().day)`. This also fixes the pre-existing duplicate-start check in `_save()` create mode which uses the same `_dateOnly`.
- **Save button `onPressed: null` when toggle unselected**: already implemented in Story 2.1. In Story 2.2: `onPressed: (_isSaving || !_periodStartSelected) ? null : _save` — unchanged logic (period start is the minimum requirement for save).
- **Stream error `handleError` wrapping in `watchCycles()`**: already in place in `cycle_repository_impl.dart`. Do NOT duplicate — `updateCycle()` uses a regular `Future`, handled by `try/catch`.
- **Drift stream timer in tests**: Widget/integration tests for DayDetailSheet need the same `pump(Duration.zero)` teardown pattern as `main_navigation_test.dart`. For the `UpdateCycleUseCase` unit test, no Flutter test setup needed.
- **`CardThemeData` not `CardTheme`**: if adding any card, check existing theme. Not relevant to this story's widgets.
- **Duplicate period start guard**: preserved in `_save()` create-mode path (Story 2.1 review fix).

---

### Key Edge Cases to Handle

1. **Opening DayDetailSheet for a date with NO existing cycle**: Create mode, period start unchecked, period end disabled. Normal Story 2.1 save path + bleedingIntensity now included.

2. **Opening DayDetailSheet for a date WITHIN a partial cycle (no endDate)**: Update mode, period start pre-checked, period end unchecked but enabled. User can log endDate and/or bleedingIntensity.

3. **Opening DayDetailSheet for a date that IS the endDate of a complete cycle**: Update mode, both period start + end pre-checked, bleedingIntensity pre-filled. User can modify.

4. **Tapping "Period end" while in update mode where cycle.endDate is null**: `_periodEndSelected` toggles to `true`, `endDate = widget.date`. Valid if `widget.date >= cycle.startDate` (guaranteed by cycle lookup).

5. **`_findCycleForDate` for a date that falls in multiple cycles**: The loop returns the FIRST match. In a valid data state there should be no overlapping cycles (each date in at most one cycle). If data is inconsistent (bug from Story 2.1's duplicate-start guard race condition — deferred), the first match is a reasonable fallback.

6. **`bleedingIntensity` chip deselect (tap again)**: `onSelect(null)` sets `_bleedingIntensity = null`. Valid — user can save a cycle with no intensity logged.

7. **`isFirstComplete` check when `cycleProvider` has loading state**: `(ref.read(cycleProvider).asData?.value ?? []).any(...)` — `?? []` means `false` when loading, which would incorrectly trigger `successPattern`. This is acceptable: if the stream is still loading (edge case), the first complete cycle check errs toward `successPattern()`, which is the better UX choice.

---

### Scope Boundaries — NOT in This Story

| Feature | Planned Story |
|---|---|
| Edit / Delete cycle entries | 2.3 |
| "Discard changes?" alert on sheet dismiss | 2.3 |
| DB-level constraint: endDate > startDate | 2.3 |
| All 8 CalendarCell visual states (predicted phase, secondary symptoms dot, etc.) | 2.4 |
| Symptoms section in DayDetailSheet | 2.5 |

Do NOT implement these in Story 2.2.

---

### References

- [Source: _bmad-output/planning-artifacts/epics.md#Story 2.2]
- [Source: _bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/EXPERIENCE.md#Day Detail Sheet]
- [Source: _bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/DESIGN.md#DayDetailSheet]
- [Source: _bmad-output/planning-artifacts/ux-designs/ux-Period Tracker-2026-06-10/DESIGN.md#CalendarCell bleeding dot]
- [Source: _bmad-output/project-context.md#Riverpod 3.0]
- [Source: _bmad-output/project-context.md#Drift 2.33.0+]
- [Source: _bmad-output/project-context.md#Enums → DB]
- [Source: _bmad-output/project-context.md#Forbidden Anti-Patterns]
- [Source: _bmad-output/implementation-artifacts/2-1-log-period-start-cycle-stack-and-calendar-foundation.md#Dev Agent Record]
- [Source: _bmad-output/implementation-artifacts/2-1-log-period-start-cycle-stack-and-calendar-foundation.md#Scope Boundaries]

## Dev Agent Record

### Agent Model Used

claude-sonnet-4-6

### Debug Log References

### Completion Notes List

- Story 2.2 context created by create-story workflow. Exhaustive analysis of Story 2.1 implementation, current code, UX design, and architecture complete.
- Key risks documented: DAO `replace()` → `write()` change (preserves `created_at`); `isFirstComplete` calculated pre-save; `ref.listen` fallback in `build()` for async cycle initialization; deselect behavior on intensity chips.
- Story 2.1 deferred items now actionable: `bleedingIntensity` mapping and `updateCycle` implementation.
- Implementation: All 8 tasks completed in sequence. `UpdateCycleUseCase` created (pure domain). `CycleMapper.toUpdateFields()` added for partial Drift writes. `CycleDAO.updateCycle()` changed from `replace()` to `write()` to preserve `created_at`. `CycleNotifier.updateCycle()` added with same error pattern as `saveCycle`. `DayDetailSheet` fully rewritten with create/update dual mode, `_PeriodEndToggle`, `_BleedingIntensityRow` pill chips, end-date validation, and correct haptic logic. `CalendarCell` consolidated to single `_cycleForDate()` pass and adds intensity dot via `Stack`. L10n: 5 new strings per locale. Lint fix: `UpdateCycleUseCase` uses initializing formal `this._repo` per project lint rules. 33/33 tests pass; `flutter analyze` zero errors.

### File List

- `lib/features/cycle/domain/entities/cycle.dart` (modified)
- `lib/features/cycle/domain/use_cases/update_cycle_use_case.dart` (created)
- `lib/features/cycle/data/mappers/cycle_mapper.dart` (modified)
- `lib/features/cycle/data/datasources/cycle_dao.dart` (modified)
- `lib/features/cycle/data/repositories/cycle_repository_impl.dart` (modified)
- `lib/features/cycle/presentation/notifiers/cycle_notifier.dart` (modified)
- `lib/features/cycle/presentation/notifiers/cycle_notifier.g.dart` (regenerated)
- `lib/features/cycle/presentation/widgets/day_detail_sheet.dart` (modified)
- `lib/features/cycle/presentation/widgets/calendar_cell.dart` (modified)
- `lib/core/l10n/app_en.arb` (modified)
- `lib/core/l10n/app_fr.arb` (modified)
- `lib/core/l10n/app_localizations.dart` (regenerated)
- `lib/core/l10n/app_localizations_en.dart` (regenerated)
- `lib/core/l10n/app_localizations_fr.dart` (regenerated)
- `test/features/cycle/domain/use_cases/update_cycle_use_case_test.dart` (created)

### Review Findings

- [x] [Review][Patch] `BleedingIntensity.values.byName()` throws `ArgumentError` on unrecognised DB string — replaced with `.where().firstOrNull` defensive parse [`lib/features/cycle/data/mappers/cycle_mapper.dart:12`]
- [x] [Review][Patch] Semantic labels "selected"/"not selected" in `_BleedingIntensityRow` are hardcoded English — replaced with `l10n.semanticsSelected`/`l10n.semanticsNotSelected` ARB keys (EN+FR) [`lib/features/cycle/presentation/widgets/day_detail_sheet.dart`]
- [x] [Review][Defer] `copyWith` cannot clear `endDate`/`bleedingIntensity` to null (null-sentinel limitation) [`lib/features/cycle/domain/entities/cycle.dart`] — deferred, pre-existing design choice; `_save()` correctly constructs `Cycle(...)` directly as documented workaround
- [x] [Review][Defer] Open-cycle `DateTime.now()` boundary: midnight race condition in `_cycleForDate`/`_findCycleForDate` [`calendar_cell.dart`, `day_detail_sheet.dart`] — deferred, pre-existing pattern; trivial edge, correct for all practical cases
- [x] [Review][Defer] `_existingCycle` stale after error recovery path: `_initialized = true` prevents re-init on subsequent stream emission [`lib/features/cycle/presentation/widgets/day_detail_sheet.dart`] — deferred, low probability; close+reopen sheet self-heals
- [x] [Review][Patch] Haptics fire on partial saves (`_periodEndSelected = false`) — AC6 requires haptics only when saving a complete cycle; wrapped haptics call in `if (_periodEndSelected)` [`lib/features/cycle/presentation/widgets/day_detail_sheet.dart:_save()`]
- [x] [Review][Patch] `updateCycle` silently succeeds when 0 DB rows are updated — added `affected == 0` check → throws `DatabaseException('Cycle not found: id=...')` [`lib/features/cycle/data/repositories/cycle_repository_impl.dart`]
- [x] [Review][Patch] French semantics gender agreement — `semanticsSelected`/`semanticsNotSelected` changed to feminine ("sélectionnée" / "non sélectionnée") to match feminine intensity labels [`lib/core/l10n/app_fr.arb`]
- [x] [Review][Defer] `copyWith(bleedingIntensity: null)` cannot clear field — pre-existing design; `_save()` constructs `Cycle(...)` directly as workaround [`lib/features/cycle/domain/entities/cycle.dart`] — deferred
- [x] [Review][Defer] End-date validation absent for new-cycle insert path — guard condition tied to `_existingCycle != null`; latent gap but cannot trigger with current UI (startDate == endDate == widget.date) [`day_detail_sheet.dart:_save()`] — deferred, low risk
- [x] [Review][Defer] Init logic duplicated between `initState` and `_initFromCycles` — refactor concern, not a correctness bug [`day_detail_sheet.dart`] — deferred
- [x] [Review][Defer] UI state not rolled back on save failure — `_bleedingIntensity`/`_periodEndSelected` retain unsaved state; SnackBar error shown, retry works [`day_detail_sheet.dart`] — deferred, acceptable UX for scope
- [x] [Review][Defer] `UpdateCycleUseCase` test covers only delegation happy path — error-propagation through notifier untested; spec AC11 minimum met [`test/features/cycle/domain/use_cases/update_cycle_use_case_test.dart`] — deferred
- [ ] [Review][Patch] Toggle fin des règles : état sélectionné+désactivé simultané — en mode création, toggler Period Start OFF ne remet pas `_periodEndSelected` à `false` ; le toggle affiche FilledButton (sélectionné) ET le hint "Set a period start first" simultanément — violation AC2 [`lib/features/cycle/presentation/widgets/day_detail_sheet.dart:~188`]
- [x] [Review][Defer] Fermeture silencieuse sur doublon de startDate sans feedback utilisateur — quand un doublon de startDate est détecté en mode création, la sheet se ferme silencieusement en supprimant les sélections (intensité, fin de règles) sans toast ni signal [`day_detail_sheet.dart:_save()`] — deferred, décision UX intentionnelle Story 2.1 ; Story 2.3 redesigne le flux édition
- [ ] [Review][Patch] `_periodEndSelected` pré-rempli à `true` pour toute date dans un cycle terminé — `_initFromCycles` utilise `existing.endDate != null` sans vérifier que `widget.date == existing.endDate` ; ouvrir la sheet pour une date au milieu d'un cycle terminé (ex. June 12 alors que endDate = June 15) puis sauvegarder tronque silencieusement le cycle à June 12 ; corriger en `existing.endDate != null && _dateOnly(widget.date) == _dateOnly(existing.endDate!)` [`lib/features/cycle/presentation/widgets/day_detail_sheet.dart:~100`]

### Change Log

- 2026-06-12: Story 2.2 created — comprehensive context engine analysis complete. Status → ready-for-dev.
- 2026-06-12: Validation pass — 7 improvements applied: (C1) fixed `_dateOnly` missing `.toLocal()` in DayDetailSheet (timezone bug vs Drift UTC DateTimes); (C2) added `bleeding_intensity.dart` import to Task 5; (E1) consolidated CalendarCell `_isInCycle`+`_bleedingIntensityForDate` into single `_cycleForDate`; (E2) disabled Period Start toggle in Update mode; (E3) documented `isFirstComplete` race as acceptable; (O1) marked `_intensityLabel`/`_intensitySemanticLabel`/`_dotSize` static; (O2) added `_dateOnly` parity to Architecture Compliance Checklist.
- 2026-06-12: Implementation complete — all 8 tasks implemented; 33/33 tests pass; flutter analyze zero errors. Status → review.
