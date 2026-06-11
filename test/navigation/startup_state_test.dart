import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/features/app_lock/presentation/notifiers/app_lock_notifier.dart';
import 'package:period_tracker/features/settings/domain/entities/app_settings.dart';
import 'package:period_tracker/features/settings/presentation/notifiers/settings_notifier.dart';
import 'package:period_tracker/navigation/startup_state.dart';

class _FakeSettings extends SettingsNotifier {
  _FakeSettings(this._value);
  final bool _value;

  @override
  Future<AppSettings> build() async =>
      AppSettings(hasSeenPrivacyScreen: _value);
}

class _FakeAppLock extends AppLockNotifier {
  _FakeAppLock(this._value);
  final bool _value;

  @override
  Future<bool> build() async => _value;
}

void main() {
  group('startupStateProvider', () {
    test('returns onboarding when hasSeenPrivacyScreen is false', () async {
      final container = ProviderContainer(
        overrides: [
          settingsProvider.overrideWith(() => _FakeSettings(false)),
          appLockProvider.overrideWith(() => _FakeAppLock(false)),
        ],
      );
      addTearDown(container.dispose);
      await container.read(settingsProvider.future);
      expect(container.read(startupStateProvider), StartupState.onboarding);
    });

    test('returns locked when hasSeenPrivacy is true and app is locked',
        () async {
      final container = ProviderContainer(
        overrides: [
          settingsProvider.overrideWith(() => _FakeSettings(true)),
          appLockProvider.overrideWith(() => _FakeAppLock(true)),
        ],
      );
      addTearDown(container.dispose);
      await container.read(settingsProvider.future);
      await container.read(appLockProvider.future);
      expect(container.read(startupStateProvider), StartupState.locked);
    });

    test('returns ready when hasSeenPrivacy is true and app is not locked',
        () async {
      final container = ProviderContainer(
        overrides: [
          settingsProvider.overrideWith(() => _FakeSettings(true)),
          appLockProvider.overrideWith(() => _FakeAppLock(false)),
        ],
      );
      addTearDown(container.dispose);
      await container.read(settingsProvider.future);
      await container.read(appLockProvider.future);
      expect(container.read(startupStateProvider), StartupState.ready);
    });
  });
}
