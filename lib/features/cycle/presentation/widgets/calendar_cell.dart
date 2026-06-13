import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/bleeding_intensity.dart';
import '../../domain/entities/cycle.dart';

class CalendarCell extends StatelessWidget {
  const CalendarCell({
    super.key,
    required this.date,
    required this.cycles,
    required this.onTap,
    this.onLongPress,
  });

  final DateTime date;
  final List<Cycle> cycles;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  static DateTime _dateOnly(DateTime dt) =>
      DateTime(dt.toLocal().year, dt.toLocal().month, dt.toLocal().day);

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

  static String _intensitySemanticLabel(
    BleedingIntensity intensity,
    AppLocalizations l10n,
  ) {
    return switch (intensity) {
      BleedingIntensity.spotting => l10n.bleedingSpotting,
      BleedingIntensity.light => l10n.bleedingLight,
      BleedingIntensity.medium => l10n.bleedingMedium,
      BleedingIntensity.heavy => l10n.bleedingHeavy,
    };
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

    final cycleForDate = _cycleForDate(date);
    final isInCycle = cycleForDate != null;
    final bleedingIntensity = cycleForDate?.bleedingIntensity;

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
    final bleedingDetail = bleedingIntensity != null
        ? ', ${_intensitySemanticLabel(bleedingIntensity, l10n)}'
        : '';
    final semanticLabel =
        '$weekdayName, $monthDayName — '
        '${isInCycle ? l10n.menstruationPhaseLabel : l10n.noDataLogged}'
        '$bleedingDetail';

    return Semantics(
      label: semanticLabel,
      button: true,
      onLongPressHint: onLongPress != null ? l10n.editOrDeleteEntryHint : null,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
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
            child: Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: Text(
                    dayLabel,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isToday ? colorScheme.primary : colorScheme.onSurface,
                      fontWeight:
                          isToday ? FontWeight.bold : FontWeight.normal,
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
          ),
        ),
      ),
    );
  }
}
