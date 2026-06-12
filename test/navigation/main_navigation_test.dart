import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/core/database/app_database.dart';
import 'package:period_tracker/core/l10n/app_localizations.dart';
import 'package:period_tracker/navigation/main_navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('MainNavigation', () {
    late AppDatabase db;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase(NativeDatabase.memory());
    });

    Widget buildTestApp() {
      return ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MainNavigation(),
        ),
      );
    }

    Future<void> teardownTest(WidgetTester tester) async {
      // Replace widget tree so ProviderScope disposes providers (cancels Drift streams).
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      // Pump zero-duration to let Drift's stream-cancel timer fire.
      await tester.pump(Duration.zero);
      await db.close();
    }

    testWidgets('renders 4 nav items, Calendar screen active by default',
        (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pump(); // initial frame
      await tester.pump(); // Drift stream emits first value (AsyncLoading → AsyncData)

      expect(find.text('Calendar'), findsOneWidget);
      expect(find.text('Trends'), findsOneWidget);
      expect(find.text('Info'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      // Calendar screen is shown by default — check for LogFAB label
      expect(find.text('Log today'), findsOneWidget);

      await teardownTest(tester);
    });

    testWidgets('tapping Settings tab shows Settings screen', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pump(); // initial frame
      await tester.pump(); // Drift stream emits first value (AsyncLoading → AsyncData)

      expect(find.text('Log today'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pump();

      expect(find.text('Settings Screen — placeholder'), findsOneWidget);

      await teardownTest(tester);
    });
  });
}
