class AppSettings {
  final bool hasSeenPrivacyScreen;
  final bool hasSeenFabPulse;

  const AppSettings({
    this.hasSeenPrivacyScreen = false,
    this.hasSeenFabPulse = false,
  });

  AppSettings copyWith({
    bool? hasSeenPrivacyScreen,
    bool? hasSeenFabPulse,
  }) => AppSettings(
    hasSeenPrivacyScreen: hasSeenPrivacyScreen ?? this.hasSeenPrivacyScreen,
    hasSeenFabPulse: hasSeenFabPulse ?? this.hasSeenFabPulse,
  );
}
