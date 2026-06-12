import 'package:flutter/material.dart';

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

  static DateTime _dateOnly(DateTime dt) => DateTime.utc(dt.year, dt.month, dt.day);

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
    final semanticLabel =
        '${_weekdayName(date.weekday)}, ${_monthDayName(date)} — '
        '${isInCycle ? 'Menstruation' : 'No data logged'}';

    return Semantics(
      label: semanticLabel,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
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

  String _weekdayName(int weekday) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(weekday - 1) % 7];
  }

  String _monthDayName(DateTime date) => '${date.month}/${date.day}';
}
