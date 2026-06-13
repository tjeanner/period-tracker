import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// The application name
  ///
  /// In en, this message translates to:
  /// **'Period Tracker'**
  String get appName;

  /// Placeholder string for l10n tooling verification
  ///
  /// In en, this message translates to:
  /// **'Period Tracker'**
  String get appPlaceholder;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navTrends.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get navTrends;

  /// No description provided for @navInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get navInfo;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @privacyContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get privacyContinue;

  /// No description provided for @privacyBlock1.
  ///
  /// In en, this message translates to:
  /// **'All your data is stored on this device. It never leaves.'**
  String get privacyBlock1;

  /// No description provided for @privacyBlock2.
  ///
  /// In en, this message translates to:
  /// **'The app has no internet permission. Your data cannot be transmitted, by design.'**
  String get privacyBlock2;

  /// No description provided for @privacyBlock3.
  ///
  /// In en, this message translates to:
  /// **'No account, no email, no sign-up. Nothing is collected.'**
  String get privacyBlock3;

  /// No description provided for @privacyBlock4.
  ///
  /// In en, this message translates to:
  /// **'Your data is encrypted on-device using your device\'s secure storage.'**
  String get privacyBlock4;

  /// No description provided for @privacyDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Period Tracker is not a medical device and must not be relied upon as a method of contraception.'**
  String get privacyDisclaimer;

  /// No description provided for @logToday.
  ///
  /// In en, this message translates to:
  /// **'Log today'**
  String get logToday;

  /// No description provided for @logFirstPeriodPrompt.
  ///
  /// In en, this message translates to:
  /// **'Log your first period to get started.'**
  String get logFirstPeriodPrompt;

  /// No description provided for @cycleSection.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get cycleSection;

  /// No description provided for @periodStart.
  ///
  /// In en, this message translates to:
  /// **'Period start'**
  String get periodStart;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @menstruationPhaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Menstruation'**
  String get menstruationPhaseLabel;

  /// No description provided for @noDataLogged.
  ///
  /// In en, this message translates to:
  /// **'No data logged'**
  String get noDataLogged;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred. Please try again.'**
  String get saveError;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load calendar data. Please restart the app.'**
  String get loadError;

  /// No description provided for @periodEnd.
  ///
  /// In en, this message translates to:
  /// **'Period end'**
  String get periodEnd;

  /// No description provided for @periodEndDisabledHint.
  ///
  /// In en, this message translates to:
  /// **'Set a period start first'**
  String get periodEndDisabledHint;

  /// No description provided for @bleedingSpotting.
  ///
  /// In en, this message translates to:
  /// **'Spotting'**
  String get bleedingSpotting;

  /// No description provided for @bleedingLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get bleedingLight;

  /// No description provided for @bleedingMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get bleedingMedium;

  /// No description provided for @bleedingHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy'**
  String get bleedingHeavy;

  /// No description provided for @endDateBeforeStartError.
  ///
  /// In en, this message translates to:
  /// **'End date must be on or after start date.'**
  String get endDateBeforeStartError;

  /// No description provided for @semanticsSelected.
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get semanticsSelected;

  /// No description provided for @semanticsNotSelected.
  ///
  /// In en, this message translates to:
  /// **'not selected'**
  String get semanticsNotSelected;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get deleteEntry;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryForDate.
  ///
  /// In en, this message translates to:
  /// **'Delete entry for {date}?'**
  String deleteEntryForDate(String date);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your changes will be lost.'**
  String get discardChangesMessage;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @editOrDeleteEntryHint.
  ///
  /// In en, this message translates to:
  /// **'Edit or delete entry'**
  String get editOrDeleteEntryHint;

  /// No description provided for @deleteError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete entry. Please try again.'**
  String get deleteError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
