import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/core/l10n/app_localizations.dart';
import 'package:period_tracker/navigation/main_navigation.dart';

Widget _buildTestApp() {
  return const ProviderScope(
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MainNavigation(),
    ),
  );
}

void main() {
  group('MainNavigation', () {
    testWidgets('renders 4 nav items, Calendar screen active by default',
        (tester) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Verify all 4 nav labels are present
      expect(find.text('Calendar'), findsOneWidget);
      expect(find.text('Trends'), findsOneWidget);
      expect(find.text('Info'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      // Calendar screen is shown by default (index 0)
      expect(
        find.text('Calendar Screen — placeholder'),
        findsOneWidget,
      );
    });

    testWidgets('tapping Settings tab shows Settings screen', (tester) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Initially Calendar screen is visible
      expect(find.text('Calendar Screen — placeholder'), findsOneWidget);

      // Tap Settings nav item
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      // Settings screen is now shown
      expect(find.text('Settings Screen — placeholder'), findsOneWidget);
    });
  });
}
