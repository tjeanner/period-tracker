import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'features/app_lock/presentation/screens/app_lock_screen.dart';
import 'features/onboarding/presentation/screens/privacy_screen.dart';
import 'navigation/main_navigation.dart';
import 'navigation/startup_state.dart';

class PeriodTrackerApp extends StatelessWidget {
  const PeriodTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Period Tracker',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Consumer(
        builder: (context, ref, _) {
          return switch (ref.watch(startupStateProvider)) {
            StartupState.onboarding => const PrivacyScreen(),
            StartupState.locked => const AppLockScreen(),
            StartupState.ready => const MainNavigation(),
          };
        },
      ),
    );
  }
}
