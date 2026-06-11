class AppSettings {
  final bool hasSeenPrivacyScreen;

  const AppSettings({this.hasSeenPrivacyScreen = false});

  AppSettings copyWith({bool? hasSeenPrivacyScreen}) => AppSettings(
    hasSeenPrivacyScreen: hasSeenPrivacyScreen ?? this.hasSeenPrivacyScreen,
  );
}
