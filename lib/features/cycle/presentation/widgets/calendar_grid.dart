import 'package:flutter/material.dart';

import '../../domain/entities/cycle.dart';
import 'calendar_cell.dart';

class CalendarGrid extends StatelessWidget {
  const CalendarGrid({
    super.key,
    required this.cycles,
    required this.displayedMonth,
    required this.onCellTap,
  });

  final List<Cycle> cycles;
  final DateTime displayedMonth;
  final void Function(DateTime) onCellTap;

  static const _weekdayHeaders = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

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
    final days = _buildDays();

    return Column(
      children: [
        Row(
          children: _weekdayHeaders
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
            );
          },
        ),
      ],
    );
  }
}
