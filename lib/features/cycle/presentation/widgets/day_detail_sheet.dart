import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/haptics.dart';
import '../../domain/entities/bleeding_intensity.dart';
import '../../domain/entities/cycle.dart';
import '../notifiers/cycle_notifier.dart';

class DayDetailSheet extends ConsumerStatefulWidget {
  const DayDetailSheet({super.key, required this.date, this.cycleToEdit});
  final DateTime date;
  final Cycle? cycleToEdit;

  @override
  ConsumerState<DayDetailSheet> createState() => _DayDetailSheetState();
}

class _DayDetailSheetState extends ConsumerState<DayDetailSheet> {
  Cycle? _existingCycle;
  bool _periodStartSelected = false;
  bool _periodEndSelected = false;
  BleedingIntensity? _bleedingIntensity;
  bool _isSaving = false;
  bool _initialized = false;
  bool _showEndDateError = false;
  bool _canPop = false;

  bool get _isEditMode => widget.cycleToEdit != null;

  bool _initialPeriodStartSelected = false;
  bool _initialPeriodEndSelected = false;
  BleedingIntensity? _initialBleedingIntensity;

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
        _periodEndSelected = existing.endDate != null &&
            _dateOnly(existing.endDate!) == _dateOnly(widget.date);
        _bleedingIntensity = existing.bleedingIntensity;
      }
      _initialPeriodStartSelected = _periodStartSelected;
      _initialPeriodEndSelected = _periodEndSelected;
      _initialBleedingIntensity = _bleedingIntensity;
    });
  }

  bool _hasUnsavedChanges() {
    return _periodStartSelected != _initialPeriodStartSelected ||
        _periodEndSelected != _initialPeriodEndSelected ||
        _bleedingIntensity != _initialBleedingIntensity;
  }

  @override
  void initState() {
    super.initState();
    if (widget.cycleToEdit != null) {
      _initialized = true;
      _existingCycle = widget.cycleToEdit;
      _periodStartSelected = true;
      _periodEndSelected = widget.cycleToEdit!.endDate != null &&
          _dateOnly(widget.cycleToEdit!.endDate!) == _dateOnly(widget.date);
      _bleedingIntensity = widget.cycleToEdit!.bleedingIntensity;
      _initialPeriodStartSelected = _periodStartSelected;
      _initialPeriodEndSelected = _periodEndSelected;
      _initialBleedingIntensity = _bleedingIntensity;
      return;
    }
    final cycles = ref.read(cycleProvider).asData?.value;
    if (cycles != null) {
      _initialized = true;
      final existing = _findCycleForDate(cycles);
      _existingCycle = existing;
      if (existing != null) {
        _periodStartSelected = true;
        _periodEndSelected = existing.endDate != null &&
            _dateOnly(existing.endDate!) == _dateOnly(widget.date);
        _bleedingIntensity = existing.bleedingIntensity;
      }
      _initialPeriodStartSelected = _periodStartSelected;
      _initialPeriodEndSelected = _periodEndSelected;
      _initialBleedingIntensity = _bleedingIntensity;
    }
  }

  Future<void> _save() async {
    if (!_periodStartSelected || _isSaving) return;

    if (_periodEndSelected && _existingCycle != null) {
      final startDate = _dateOnly(_existingCycle!.startDate);
      final endDate = _dateOnly(widget.date);
      if (endDate.isBefore(startDate)) {
        setState(() => _showEndDateError = true);
        return;
      }
    }

    final isFirstComplete = _periodEndSelected &&
        !(ref.read(cycleProvider).asData?.value ?? []).any((c) => c.endDate != null);

    setState(() {
      _isSaving = true;
      _showEndDateError = false;
    });

    try {
      if (_existingCycle != null) {
        final updated = Cycle(
          id: _existingCycle!.id,
          startDate: _existingCycle!.startDate,
          endDate: _periodEndSelected
              ? widget.date
              : (_existingCycle!.endDate != null && _dateOnly(_existingCycle!.endDate!) == _dateOnly(widget.date)
                  ? null
                  : _existingCycle!.endDate),
          bleedingIntensity: _bleedingIntensity,
        );
        await ref.read(cycleProvider.notifier).updateCycle(updated);
      } else {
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

      if (!mounted) return;
      if (_periodEndSelected) {
        await (isFirstComplete ? AppHaptics.successPattern() : AppHaptics.mediumImpact());
      }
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

    ref.listen<AsyncValue<List<Cycle>>>(cycleProvider, (_, next) {
      next.whenData(_initFromCycles);
    });

    return PopScope(
      canPop: _canPop,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop || _isSaving) return;
        if (!_hasUnsavedChanges()) {
          setState(() => _canPop = true);
          if (mounted) Navigator.of(context).pop();
          return;
        }
        final navigator = Navigator.of(context);
        final discard = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.discardChangesTitle),
            content: Text(l10n.discardChangesMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(l10n.keepEditing),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                child: Text(l10n.discard),
              ),
            ],
          ),
        );
        if (discard == true && mounted) {
          setState(() => _canPop = true);
          navigator.pop();
        }
      },
      child: SafeArea(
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
                    onTap: _existingCycle != null
                        ? null
                        : () => setState(() {
                              _periodStartSelected = !_periodStartSelected;
                              if (!_periodStartSelected) {
                                _periodEndSelected = false;
                                _showEndDateError = false;
                              }
                            }),
                  ),
                  const SizedBox(height: AppSpacing.denseGap),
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
                  if (_periodStartSelected) ...[
                    const SizedBox(height: AppSpacing.componentGap),
                    _BleedingIntensityRow(
                      selected: _bleedingIntensity,
                      onSelect: (intensity) =>
                          setState(() => _bleedingIntensity = intensity),
                    ),
                  ],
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
                  disabledBackgroundColor:
                      colorScheme.primary.withValues(alpha: 0.5),
                ),
                child: Text(_isEditMode ? l10n.update : l10n.save),
              ),
            ),
          ),
        ],
      ),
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
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: label,
      selected: selected,
      child: selected
          ? FilledButton(onPressed: onTap, child: Text(label))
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
                  onPressed: onTap,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: enabled
                          ? colorScheme.outline
                          : colorScheme.outline.withValues(alpha: 0.4),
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

class _BleedingIntensityRow extends StatelessWidget {
  const _BleedingIntensityRow({required this.selected, required this.onSelect});

  final BleedingIntensity? selected;
  final ValueChanged<BleedingIntensity?> onSelect;

  static String _intensityLabel(BleedingIntensity intensity, AppLocalizations l10n) {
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
    final colorScheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: AppSpacing.denseGap,
      children: BleedingIntensity.values.map((intensity) {
        final isSelected = selected == intensity;
        final label = _intensityLabel(intensity, l10n);
        return Semantics(
          label: '$label — ${isSelected ? l10n.semanticsSelected : l10n.semanticsNotSelected}',
          button: true,
          child: isSelected
              ? FilledButton(
                  style: FilledButton.styleFrom(
                    shape: const StadiumBorder(),
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => onSelect(null),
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
}
