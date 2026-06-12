import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../settings/presentation/notifiers/settings_notifier.dart';

class LogFAB extends ConsumerStatefulWidget {
  const LogFAB({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  ConsumerState<LogFAB> createState() => _LogFABState();
}

class _LogFABState extends ConsumerState<LogFAB>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  bool _pulseStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.08), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Handles case where settings are already resolved at mount time
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeStartPulse());
  }

  void _maybeStartPulse() {
    if (_pulseStarted || !mounted) return;
    final settings = ref.read(settingsProvider);
    if (!settings.hasValue) return; // still loading — ref.listen will retry
    if (settings.requireValue.hasSeenFabPulse) return; // already seen
    _pulseStarted = true;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (!reduceMotion) {
      _controller.forward().then((_) {
        if (!mounted) return;
        ref.read(settingsProvider.notifier).markFabPulseSeen();
      });
    } else {
      ref.read(settingsProvider.notifier).markFabPulseSeen();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    // Retry pulse each time settings state changes (loading → data)
    ref.listen(settingsProvider, (prev, next) => _maybeStartPulse());

    return Semantics(
      button: true,
      label: l10n.logToday,
      child: ScaleTransition(
        scale: _scale,
        child: FilledButton.icon(
          onPressed: widget.onTap,
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sectionGap,
              vertical: AppSpacing.componentGap,
            ),
          ),
          icon: const Icon(Icons.add),
          label: Text(l10n.logToday),
        ),
      ),
    );
  }
}
