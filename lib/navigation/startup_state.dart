import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/app_lock/presentation/notifiers/app_lock_notifier.dart';
import '../features/settings/presentation/notifiers/settings_notifier.dart';

part 'startup_state.g.dart';

enum StartupState { onboarding, locked, ready }

@riverpod
StartupState startupState(Ref ref) {
  final settingsAsync = ref.watch(settingsProvider);
  // AsyncLoading → onboarding (intentional default, see dev notes)
  // AsyncError   → onboarding (safe fallback; returning users re-accept on next good launch)
  final hasSeenPrivacy =
      settingsAsync.asData?.value.hasSeenPrivacyScreen ?? false;
  if (!hasSeenPrivacy) return StartupState.onboarding;

  final lockAsync = ref.watch(appLockProvider);
  // AsyncError → fail-open (unlocked); full lock error handling deferred to Story 5.2
  final isLocked = lockAsync.asData?.value ?? false;
  if (isLocked) return StartupState.locked;

  return StartupState.ready;
}
