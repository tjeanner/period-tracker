import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';

class MonthHeader extends StatelessWidget {
  const MonthHeader({
    super.key,
    required this.displayedMonth,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime displayedMonth;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final monthYear = DateFormat.yMMMM(locale).format(displayedMonth);

    return Row(
      children: [
        Semantics(
          label: l10n.previousMonth,
          child: IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: onPrevious,
          ),
        ),
        Expanded(
          child: Center(
            child: Text(
              monthYear,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        Semantics(
          label: l10n.nextMonth,
          child: IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: onNext,
          ),
        ),
      ],
    );
  }
}
