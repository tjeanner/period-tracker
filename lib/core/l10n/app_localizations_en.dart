// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Period Tracker';

  @override
  String get appPlaceholder => 'Period Tracker';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navTrends => 'Trends';

  @override
  String get navInfo => 'Info';

  @override
  String get navSettings => 'Settings';

  @override
  String get privacyContinue => 'Continue';

  @override
  String get privacyBlock1 =>
      'All your data is stored on this device. It never leaves.';

  @override
  String get privacyBlock2 =>
      'The app has no internet permission. Your data cannot be transmitted, by design.';

  @override
  String get privacyBlock3 =>
      'No account, no email, no sign-up. Nothing is collected.';

  @override
  String get privacyBlock4 =>
      'Your data is encrypted on-device using your device\'s secure storage.';

  @override
  String get privacyDisclaimer =>
      'Period Tracker is not a medical device and must not be relied upon as a method of contraception.';

  @override
  String get logToday => 'Log today';

  @override
  String get logFirstPeriodPrompt => 'Log your first period to get started.';

  @override
  String get cycleSection => 'Cycle';

  @override
  String get periodStart => 'Period start';

  @override
  String get save => 'Save';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get today => 'Today';

  @override
  String get menstruationPhaseLabel => 'Menstruation';

  @override
  String get noDataLogged => 'No data logged';

  @override
  String get saveError => 'An error occurred. Please try again.';

  @override
  String get loadError =>
      'Could not load calendar data. Please restart the app.';

  @override
  String get periodEnd => 'Period end';

  @override
  String get periodEndDisabledHint => 'Set a period start first';

  @override
  String get bleedingSpotting => 'Spotting';

  @override
  String get bleedingLight => 'Light';

  @override
  String get bleedingMedium => 'Medium';

  @override
  String get bleedingHeavy => 'Heavy';

  @override
  String get endDateBeforeStartError =>
      'End date must be on or after start date.';

  @override
  String get semanticsSelected => 'selected';

  @override
  String get semanticsNotSelected => 'not selected';

  @override
  String get update => 'Update';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get deleteEntry => 'Delete entry';

  @override
  String get deleteEntryTitle => 'Delete entry';

  @override
  String deleteEntryForDate(String date) {
    return 'Delete entry for $date?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesMessage => 'Your changes will be lost.';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get discard => 'Discard';

  @override
  String get editOrDeleteEntryHint => 'Edit or delete entry';

  @override
  String get deleteError => 'Could not delete entry. Please try again.';
}
