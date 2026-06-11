import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/core/l10n/app_localizations.dart';
import 'package:period_tracker/features/onboarding/presentation/screens/privacy_screen.dart';
import 'package:period_tracker/features/settings/domain/entities/app_settings.dart';
import 'package:period_tracker/features/settings/presentation/notifiers/settings_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSettingsNotifier extends SettingsNotifier {
  bool markCalled = false;

  @override
  Future<AppSettings> build() async =>
      const AppSettings(hasSeenPrivacyScreen: false);

  @override
  Future<void> markPrivacySeen() async {
    markCalled = true;
  }
}

Widget _buildSubject({SettingsNotifier? notifier}) {
  return ProviderScope(
    overrides: [
      if (notifier != null) settingsProvider.overrideWith(() => notifier),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PrivacyScreen(),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('renders all 4 content block icons', (tester) async {
    await tester.pumpWidget(_buildSubject());
    await tester.pump();

    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);
    expect(find.byIcon(Icons.person_off), findsOneWidget);
    expect(find.byIcon(Icons.enhanced_encryption), findsOneWidget);
  });

  testWidgets('renders Continue button', (tester) async {
    await tester.pumpWidget(_buildSubject());
    await tester.pump();

    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('tapping Continue calls markPrivacySeen', (tester) async {
    final notifier = _FakeSettingsNotifier();
    await tester.pumpWidget(_buildSubject(notifier: notifier));
    await tester.pump();

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(notifier.markCalled, isTrue);
  });

  testWidgets('does not overflow at 200% text scale', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (ctx, child) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
              textScaler: const TextScaler.linear(2.0),
            ),
            child: child!,
          ),
          home: const PrivacyScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final buttonFinder = find.byType(FilledButton);
    expect(buttonFinder, findsOneWidget);
    expect(tester.getSize(buttonFinder).height, greaterThanOrEqualTo(52));
  });

  testWidgets('renders in French locale', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith(() => _FakeSettingsNotifier())],
        child: const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PrivacyScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Continuer'), findsOneWidget);
  });
}
