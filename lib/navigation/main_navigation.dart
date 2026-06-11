import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/app_localizations.dart';
import '../features/cycle/presentation/screens/calendar_screen.dart';
import '../features/info/presentation/screens/info_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/trends/presentation/screens/trends_screen.dart';

class _TabIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) => state = index;
}

final _activeTabIndexProvider = NotifierProvider<_TabIndexNotifier, int>(
  _TabIndexNotifier.new,
);

class MainNavigation extends ConsumerWidget {
  const MainNavigation({super.key});

  static const _screens = [
    CalendarScreen(),
    TrendsScreen(),
    InfoScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(_activeTabIndexProvider);
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: index, children: _screens),
      ),
      bottomNavigationBar: isIOS
          ? _buildCupertinoNavBar(context, ref, index)
          : _buildMaterialNavBar(context, ref, index),
    );
  }

  Widget _buildMaterialNavBar(BuildContext context, WidgetRef ref, int index) {
    return NavigationBar(
      selectedIndex: index,
      onDestinationSelected:
          (i) => ref.read(_activeTabIndexProvider.notifier).setIndex(i),
      destinations: _destinations(context),
    );
  }

  Widget _buildCupertinoNavBar(BuildContext context, WidgetRef ref, int index) {
    final theme = Theme.of(context);
    return BottomNavigationBar(
      currentIndex: index,
      onTap: (i) => ref.read(_activeTabIndexProvider.notifier).setIndex(i),
      type: BottomNavigationBarType.fixed,
      backgroundColor: CupertinoColors.systemBackground.resolveFrom(context),
      selectedItemColor: theme.colorScheme.primary,
      unselectedItemColor: CupertinoColors.inactiveGray,
      items: _navBarItems(context),
    );
  }

  List<NavigationDestination> _destinations(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      NavigationDestination(
        icon: const Icon(Icons.calendar_month_outlined),
        selectedIcon: const Icon(Icons.calendar_month),
        label: l10n.navCalendar,
      ),
      NavigationDestination(
        icon: const Icon(Icons.show_chart_outlined),
        selectedIcon: const Icon(Icons.show_chart),
        label: l10n.navTrends,
      ),
      NavigationDestination(
        icon: const Icon(Icons.info_outline),
        selectedIcon: const Icon(Icons.info),
        label: l10n.navInfo,
      ),
      NavigationDestination(
        icon: const Icon(Icons.settings_outlined),
        selectedIcon: const Icon(Icons.settings),
        label: l10n.navSettings,
      ),
    ];
  }

  List<BottomNavigationBarItem> _navBarItems(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      BottomNavigationBarItem(
        icon: const Icon(Icons.calendar_month_outlined),
        activeIcon: const Icon(Icons.calendar_month),
        label: l10n.navCalendar,
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.show_chart_outlined),
        activeIcon: const Icon(Icons.show_chart),
        label: l10n.navTrends,
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.info_outline),
        activeIcon: const Icon(Icons.info),
        label: l10n.navInfo,
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.settings_outlined),
        activeIcon: const Icon(Icons.settings),
        label: l10n.navSettings,
      ),
    ];
  }
}
