import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/app.dart';
import 'package:period_tracker/core/database/app_database.dart';
import 'package:period_tracker/features/app_lock/presentation/notifiers/app_lock_notifier.dart';
import 'package:period_tracker/navigation/main_navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAppLock extends AppLockNotifier {
  @override
  Future<bool> build() async => false;
}

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'hasSeenPrivacyScreen': true});
    final db = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appLockProvider.overrideWith(() => _FakeAppLock()),
        ],
        child: const PeriodTrackerApp(),
      ),
    );
    await tester.pump();
    expect(find.byType(MainNavigation), findsOneWidget);
    // Replace widget tree so ProviderScope disposes providers (cancels Drift streams).
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    // Pump zero-duration to let Drift's stream-cancel timer fire.
    await tester.pump(Duration.zero);
    await db.close();
  });
}
