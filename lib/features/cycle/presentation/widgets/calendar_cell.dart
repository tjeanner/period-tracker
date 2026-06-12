import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/cycle.dart';

class CalendarCell extends StatelessWidget {
  const CalendarCell({
    super.key,
    required this.date,
    required this.cycles,
    required this.onTap,
  });

  final DateTime date;
  final List<Cycle> cycles;
  final VoidCallback onTap;

  static DateTime _dateOnly(DateTime dt) =>
      DateTime(dt.toLocal().year, dt.toLocal().month, dt.toLocal().day);

  bool _isInCycle(DateTime date) {
    final d = _dateOnly(date);
    for (final cycle in cycles) {
      final start = _dateOnly(cycle.startDate);
      final end = _dateOnly(cycle.endDate ?? DateTime.now());
      if (!d.isBefore(start) && !d.isAfter(end)) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final today = _dateOnly(DateTime.now());
    final cellDate = _dateOnly(date);
    final isToday = cellDate == today;
    final isInCycle = _isInCycle(date);

    Color bgColor;
    if (isInCycle) {
      bgColor = isDark
          ? AppColors.phaseMenstruation.withValues(alpha: 0.15)
          : AppColors.phaseMenstruationTint;
    } else if (isToday) {
      bgColor = colorScheme.primaryContainer;
    } else {
      bgColor = colorScheme.surface;
    }

    final dayLabel = date.day.toString();
    final weekdayName = DateFormat('EEEE', locale).format(date);
    final monthDayName = DateFormat.MMMd(locale).format(date);
    final semanticLabel =
        '$weekdayName, $monthDayName — '
        '${isInCycle ? l10n.menstruationPhaseLabel : l10n.noDataLogged}';

    return Semantics(
      label: semanticLabel,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Container(
            margin: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
              border: isToday
                  ? Border.all(color: colorScheme.primary, width: 2)
                  : null,
            ),
            child: Center(
              child: Text(
                dayLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isToday ? colorScheme.primary : colorScheme.onSurface,
                  fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
