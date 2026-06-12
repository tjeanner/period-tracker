import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/app_settings.dart';

part 'settings_notifier.g.dart';

const _kHasSeenPrivacyScreen = 'hasSeenPrivacyScreen';
const _kHasSeenFabPulse = 'hasSeenFabPulse';

@Riverpod(keepAlive: true)
class SettingsNotifier extends _$SettingsNotifier {
  @override
  Future<AppSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      hasSeenPrivacyScreen: prefs.getBool(_kHasSeenPrivacyScreen) ?? false,
      hasSeenFabPulse: prefs.getBool(_kHasSeenFabPulse) ?? false,
    );
  }

  Future<void> markPrivacySeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHasSeenPrivacyScreen, true);
    if (!state.hasValue) return;
    state = AsyncValue.data(
      state.requireValue.copyWith(hasSeenPrivacyScreen: true),
    );
  }

  Future<void> markFabPulseSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHasSeenFabPulse, true);
    if (!state.hasValue) return;
    state = AsyncValue.data(
      state.requireValue.copyWith(hasSeenFabPulse: true),
    );
  }
}
