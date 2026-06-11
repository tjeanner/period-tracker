import 'package:drift/native.dart';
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
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appLockProvider.overrideWith(() => _FakeAppLock()),
        ],
        child: const PeriodTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MainNavigation), findsOneWidget);
  });
}
