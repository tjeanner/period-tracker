import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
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

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sheetAnimController;

  @override
  void initState() {
    super.initState();
    _sheetAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _sheetAnimController.dispose();
    super.dispose();
  }

  void _openDayDetailSheet(BuildContext context, DateTime date) {
    _sheetAnimController.reset();
    final container = ProviderScope.containerOf(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      transitionAnimationController: _sheetAnimController,
      builder: (_) => UncontrolledProviderScope(
        container: container,
        child: DayDetailSheet(date: date),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    ),
                    loading: () => _CalendarBody(
                      cycles: const [],
                      displayedMonth: displayedMonth,
                      onCellTap: (date) => _openDayDetailSheet(context, date),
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
    this.showEmptyState = true,
  });

  final List<Cycle> cycles;
  final DateTime displayedMonth;
  final void Function(DateTime) onCellTap;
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
          ),
        ],
      ),
    );
  }
}
