import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/haptics.dart';
import '../../domain/entities/cycle.dart';
import '../notifiers/cycle_notifier.dart';

class DayDetailSheet extends ConsumerStatefulWidget {
  const DayDetailSheet({super.key, required this.date});
  final DateTime date;

  @override
  ConsumerState<DayDetailSheet> createState() => _DayDetailSheetState();
}

class _DayDetailSheetState extends ConsumerState<DayDetailSheet> {
  bool _periodStartSelected = false;
  bool _isSaving = false;

  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  Future<void> _save() async {
    if (!_periodStartSelected || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      final cycles = ref.read(cycleProvider).asData?.value ?? [];
      final targetDate = _dateOnly(widget.date);
      if (cycles.any((c) => _dateOnly(c.startDate) == targetDate)) {
        if (mounted) Navigator.of(context).pop();
        return;
      }
      final cycle = Cycle(
        id: 0,
        startDate: widget.date,
        endDate: null,
      );
      await ref.read(cycleProvider.notifier).saveCycle(cycle);
      // saveCycle rethrows on failure — only reached on success
      if (!mounted) return;
      await AppHaptics.mediumImpact();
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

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
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sheetInternalPadding,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                DateFormatter.formatDate(widget.date, context),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          const Divider(),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.sheetInternalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.cycleSection,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.componentGap),
                  _PeriodStartToggle(
                    selected: _periodStartSelected,
                    label: l10n.periodStart,
                    onTap: () => setState(
                      () => _periodStartSelected = !_periodStartSelected,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontalPadding,
              vertical: AppSpacing.componentGap,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: (_isSaving || !_periodStartSelected) ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  disabledBackgroundColor: colorScheme.primary.withValues(alpha: 0.5),
                ),
                child: Text(l10n.save),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodStartToggle extends StatelessWidget {
  const _PeriodStartToggle({
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: label,
      selected: selected,
      child: selected
          ? FilledButton(
              onPressed: onTap,
              child: Text(label),
            )
          : OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: colorScheme.outline),
              ),
              child: Text(label),
            ),
    );
  }
}
