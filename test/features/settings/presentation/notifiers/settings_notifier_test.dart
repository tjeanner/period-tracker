import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/features/settings/presentation/notifiers/settings_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SettingsNotifier', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('initial state has hasSeenPrivacyScreen = false', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final state = await container.read(settingsProvider.future);
      expect(state.hasSeenPrivacyScreen, false);
    });

    test('markPrivacySeen updates state and persists', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(settingsProvider.future);
      await container.read(settingsProvider.notifier).markPrivacySeen();
      expect(
        container.read(settingsProvider).requireValue.hasSeenPrivacyScreen,
        true,
      );
      // Verify persistence: new container reads same prefs
      final container2 = ProviderContainer();
      addTearDown(container2.dispose);
      final state2 = await container2.read(settingsProvider.future);
      expect(state2.hasSeenPrivacyScreen, true);
    });
  });
}
