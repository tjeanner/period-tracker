import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/haptics.dart';
import '../../domain/entities/cycle.dart';
import '../notifiers/cycle_notifier.dart';
import '../widgets/calendar_grid.dart';
import '../widgets/day_detail_sheet.dart';
import '../widgets/log_fab.dart';
import '../widgets/month_header.dart';

part 'calendar_screen.g.dart';

@riverpod
class _DisplayedMonth extends _$DisplayedMonth {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void previous() => state = DateTime(state.year, state.month - 1);
  void next() => state = DateTime(state.year, state.month + 1);
}

enum _CycleContextAction { edit }

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  static DateTime _dateOnly(DateTime dt) =>
      DateTime(dt.toLocal().year, dt.toLocal().month, dt.toLocal().day);

  static Cycle? _cycleForDate(DateTime date, List<Cycle> cycles) {
    final d = _dateOnly(date);
    for (final cycle in cycles) {
      final start = _dateOnly(cycle.startDate);
      final end = _dateOnly(cycle.endDate ?? DateTime.now());
      if (!d.isBefore(start) && !d.isAfter(end)) return cycle;
    }
    return null;
  }

  void _openDayDetailSheet(BuildContext context, DateTime date, {Cycle? cycleToEdit}) {
    final container = ProviderScope.containerOf(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      builder: (_) => UncontrolledProviderScope(
        container: container,
        child: DayDetailSheet(date: date, cycleToEdit: cycleToEdit),
      ),
    );
  }

  Future<void> _openContextMenu(
    BuildContext context,
    DateTime date,
    List<Cycle> cycles,
  ) async {
    final cycle = _cycleForDate(date, cycles);
    if (cycle == null) {
      _openDayDetailSheet(context, date);
      return;
    }

    final container = ProviderScope.containerOf(context);
    final action = await showModalBottomSheet<_CycleContextAction>(
      context: context,
      builder: (_) => UncontrolledProviderScope(
        container: container,
        child: _CycleActionSheet(date: date, cycle: cycle),
      ),
    );

    if (!context.mounted) return;
    if (action == _CycleContextAction.edit) {
      _openDayDetailSheet(context, date, cycleToEdit: cycle);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cyclesAsync = ref.watch(cycleProvider);
    final displayedMonth = ref.watch(_displayedMonthProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                MonthHeader(
                  displayedMonth: displayedMonth,
                  onPrevious: () =>
                      ref.read(_displayedMonthProvider.notifier).previous(),
                  onNext: () =>
                      ref.read(_displayedMonthProvider.notifier).next(),
                ),
                Expanded(
                  child: cyclesAsync.when(
                    data: (cycles) => _CalendarBody(
                      cycles: cycles,
                      displayedMonth: displayedMonth,
                      onCellTap: (date) => _openDayDetailSheet(context, date),
                      onCellLongPress: (date) => _openContextMenu(context, date, cycles),
                    ),
                    loading: () => _CalendarBody(
                      cycles: const [],
                      displayedMonth: displayedMonth,
                      onCellTap: (date) => _openDayDetailSheet(context, date),
                      onCellLongPress: (date) => _openDayDetailSheet(context, date),
                      showEmptyState: false,
                    ),
                    error: (e, s) => Center(
                      child: Text(AppLocalizations.of(context).loadError),
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              bottom: 16,
              right: 16,
              child: LogFAB(
                onTap: () => _openDayDetailSheet(context, DateTime.now()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarBody extends StatelessWidget {
  const _CalendarBody({
    required this.cycles,
    required this.displayedMonth,
    required this.onCellTap,
    required this.onCellLongPress,
    this.showEmptyState = true,
  });

  final List<Cycle> cycles;
  final DateTime displayedMonth;
  final void Function(DateTime) onCellTap;
  final void Function(DateTime) onCellLongPress;
  final bool showEmptyState;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      child: Column(
        children: [
          if (cycles.isEmpty && showEmptyState)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sheetInternalPadding),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.cardInternalPadding),
                  child: Text(
                    l10n.logFirstPeriodPrompt,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          CalendarGrid(
            cycles: cycles,
            displayedMonth: displayedMonth,
            onCellTap: onCellTap,
            onCellLongPress: onCellLongPress,
          ),
        ],
      ),
    );
  }
}

class _CycleActionSheet extends ConsumerStatefulWidget {
  const _CycleActionSheet({required this.date, required this.cycle});
  final DateTime date;
  final Cycle cycle;

  @override
  ConsumerState<_CycleActionSheet> createState() => _CycleActionSheetState();
}

class _CycleActionSheetState extends ConsumerState<_CycleActionSheet> {
  bool _isDeleting = false;

  Future<void> _handleDelete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteEntryTitle),
        content: Text(
          l10n.deleteEntryForDate(
            DateFormatter.formatDate(widget.date, context),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await AppHaptics.mediumImpact();
    setState(() => _isDeleting = true);
    try {
      await ref.read(cycleProvider.notifier).deleteCycle(widget.cycle.id);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _isDeleting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).deleteError)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.denseGap),
          Center(
            child: Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.neutral300,
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.denseGap),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(l10n.editEntry),
            onTap: _isDeleting
                ? null
                : () => Navigator.of(context).pop(_CycleContextAction.edit),
          ),
          ListTile(
            leading: Icon(Icons.delete_outline, color: AppColors.error),
            title: Text(
              l10n.deleteEntry,
              style: TextStyle(color: AppColors.error),
            ),
            onTap: _isDeleting ? null : _handleDelete,
          ),
          const SizedBox(height: AppSpacing.denseGap),
        ],
      ),
    );
  }
}
