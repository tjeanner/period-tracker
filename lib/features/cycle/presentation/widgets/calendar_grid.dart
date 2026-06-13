import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/cycle.dart';
import 'calendar_cell.dart';

class CalendarGrid extends StatelessWidget {
  const CalendarGrid({
    super.key,
    required this.cycles,
    required this.displayedMonth,
    required this.onCellTap,
    this.onCellLongPress,
  });

  final List<Cycle> cycles;
  final DateTime displayedMonth;
  final void Function(DateTime) onCellTap;
  final void Function(DateTime)? onCellLongPress;

  // Jan 6 2025 is a Monday — reference date for generating localized weekday headers
  static final _refMonday = DateTime(2025, 1, 6);

  List<DateTime?> _buildDays() {
    final firstDay = DateTime(displayedMonth.year, displayedMonth.month, 1);
    final daysInMonth =
        DateTime(displayedMonth.year, displayedMonth.month + 1, 0).day;
    final startOffset = (firstDay.weekday - 1) % 7;
    final cells = <DateTime?>[];
    for (var i = 0; i < startOffset; i++) {
      cells.add(null);
    }
    for (var d = 1; d <= daysInMonth; d++) {
      cells.add(DateTime(displayedMonth.year, displayedMonth.month, d));
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final weekdayHeaders = List.generate(
      7,
      (i) => DateFormat('EEEEE', locale).format(_refMonday.add(Duration(days: i))),
    );
    final days = _buildDays();

    return Column(
      children: [
        Row(
          children: weekdayHeaders
              .map(
                (h) => Expanded(
                  child: Center(
                    child: Text(
                      h,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1,
          ),
          itemCount: days.length,
          itemBuilder: (context, index) {
            final day = days[index];
            if (day == null) return const SizedBox.shrink();
            return CalendarCell(
              date: day,
              cycles: cycles,
              onTap: () => onCellTap(day),
              onLongPress: onCellLongPress != null ? () => onCellLongPress!(day) : null,
            );
          },
        ),
      ],
    );
  }
}
