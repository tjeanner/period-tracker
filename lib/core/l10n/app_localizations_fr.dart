// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Suivi de cycle';

  @override
  String get appPlaceholder => 'Suivi de cycle';

  @override
  String get navCalendar => 'Calendrier';

  @override
  String get navTrends => 'Tendances';

  @override
  String get navInfo => 'Infos';

  @override
  String get navSettings => 'Réglages';

  @override
  String get privacyContinue => 'Continuer';

  @override
  String get privacyBlock1 =>
      'Toutes vos données sont stockées sur cet appareil. Elles ne le quittent jamais.';

  @override
  String get privacyBlock2 =>
      'L\'application n\'a pas de permission internet. Vos données ne peuvent pas être transmises, par conception.';

  @override
  String get privacyBlock3 =>
      'Aucun compte, aucun e-mail, aucune inscription. Rien n\'est collecté.';

  @override
  String get privacyBlock4 =>
      'Vos données sont chiffrées sur l\'appareil grâce au stockage sécurisé de votre appareil.';

  @override
  String get privacyDisclaimer =>
      'Suivi de cycle n\'est pas un dispositif médical et ne doit pas être utilisé comme méthode de contraception.';

  @override
  String get logToday => 'Enregistrer aujourd\'hui';

  @override
  String get logFirstPeriodPrompt =>
      'Enregistrez vos premières règles pour commencer.';

  @override
  String get cycleSection => 'Cycle';

  @override
  String get periodStart => 'Début des règles';

  @override
  String get save => 'Enregistrer';

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get menstruationPhaseLabel => 'Menstruation';

  @override
  String get noDataLogged => 'Aucune donnée enregistrée';

  @override
  String get saveError => 'Une erreur s\'est produite. Veuillez réessayer.';

  @override
  String get loadError =>
      'Impossible de charger le calendrier. Veuillez redémarrer l\'application.';

  @override
  String get periodEnd => 'Fin des règles';

  @override
  String get periodEndDisabledHint =>
      'Commencez par définir un début de règles';

  @override
  String get bleedingSpotting => 'Spotting';

  @override
  String get bleedingLight => 'Légères';

  @override
  String get bleedingMedium => 'Moyennes';

  @override
  String get bleedingHeavy => 'Abondantes';

  @override
  String get endDateBeforeStartError =>
      'La date de fin doit être identique ou postérieure à la date de début.';

  @override
  String get semanticsSelected => 'sélectionnée';

  @override
  String get semanticsNotSelected => 'non sélectionnée';

  @override
  String get update => 'Mettre à jour';

  @override
  String get editEntry => 'Modifier l\'entrée';

  @override
  String get deleteEntry => 'Supprimer l\'entrée';

  @override
  String get deleteEntryTitle => 'Supprimer l\'entrée';

  @override
  String deleteEntryForDate(String date) {
    return 'Supprimer l\'entrée pour le $date ?';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get discardChangesTitle => 'Abandonner les modifications ?';

  @override
  String get discardChangesMessage => 'Vos modifications seront perdues.';

  @override
  String get keepEditing => 'Continuer l\'édition';

  @override
  String get discard => 'Abandonner';

  @override
  String get editOrDeleteEntryHint => 'Modifier ou supprimer l\'entrée';

  @override
  String get deleteError =>
      'Impossible de supprimer l\'entrée. Veuillez réessayer.';
}
