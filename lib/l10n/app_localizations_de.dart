// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Diamond Community';

  @override
  String get welcomeTitle => 'Willkommen bei der Diamond Community';

  @override
  String get welcomeSubtitle =>
      'Entdecke Teams, Aktivitäten und Lerninhalte an einem Ort.';

  @override
  String get quickAccess => 'Schnellzugriff';

  @override
  String get community => 'Community';

  @override
  String get communitySummary =>
      'Updates, Gespräche und lokale Baseball- und Softball-Netzwerke.';

  @override
  String get communityPlaceholder =>
      'Community-Updates und Diskussionen kommen bald.';

  @override
  String get home => 'Startseite';

  @override
  String get discover => 'Entdecken';

  @override
  String get communities => 'Communitys';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get notificationEmptyState => 'Du hast noch keine Benachrichtigungen.';

  @override
  String get teams => 'Teams';

  @override
  String get teamsSummary =>
      'Vereine, Mitgliedschaften und Teamplanung verwalten.';

  @override
  String get teamsPlaceholder =>
      'Teamseiten und Mitgliederverwaltung werden hier verfügbar sein.';

  @override
  String get teamsPageDescription =>
      'Entdecke bestehende Baseball- und Softball-Teams oder erstelle dein eigenes.';

  @override
  String get myTeamsSectionTitle => 'Meine Teams';

  @override
  String get myTeamsSignedOutMessage =>
      'Melde dich an, um deine Teams zu sehen und zu verwalten.';

  @override
  String get myTeamsEmptyState => 'Du hast noch keine Teams erstellt.';

  @override
  String get myTeamsLoadError => 'Deine Teams konnten nicht geladen werden.';

  @override
  String get myTeamsRetryAction => 'Erneut versuchen';

  @override
  String get teamOwnerBadge => 'Dein Team';

  @override
  String get createYourFirstTeamAction => 'Erstelle dein erstes Team';

  @override
  String get discoverTeamsSectionTitle => 'Teams entdecken';

  @override
  String get teamSearchHint => 'Teams suchen';

  @override
  String get cityFilterHint => 'Nach Stadt filtern';

  @override
  String get countryFilterHint => 'Nach Land filtern';

  @override
  String get teamEmptyState =>
      'Keine öffentlichen Teams passen zu deinen aktuellen Filtern.';

  @override
  String get teamLoadError => 'Teams konnten nicht geladen werden';

  @override
  String get teamRecruitingOpen => 'Aufnahme offen';

  @override
  String get teamRecruitingClosed => 'Zurzeit keine offenen Stellen';

  @override
  String get createTeamAction => 'Team erstellen';

  @override
  String get createTeamTitle => 'Team erstellen';

  @override
  String get editTeamTitle => 'Team bearbeiten';

  @override
  String get saveTeamAction => 'Änderungen speichern';

  @override
  String get teamEditAction => 'Team bearbeiten';

  @override
  String get teamDeleteAction => 'Team löschen';

  @override
  String get teamDeleteDialogTitle => 'Team löschen?';

  @override
  String teamDeleteDialogContent(Object teamName) {
    return 'Dadurch wird $teamName dauerhaft gelöscht. Diese Aktion kann nicht rückgängig gemacht werden.';
  }

  @override
  String get teamDeleteConfirmAction => 'Löschen';

  @override
  String get teamDeleteCancelAction => 'Abbrechen';

  @override
  String get teamDeleteError =>
      'Das Team konnte nicht gelöscht werden. Bitte versuche es erneut.';

  @override
  String get teamUpdateError =>
      'Das Team konnte nicht aktualisiert werden. Bitte versuche es erneut.';

  @override
  String get teamUpdatePermissionError =>
      'Du kannst nur deine eigenen Teams bearbeiten.';

  @override
  String get teamUpdateNetworkError =>
      'Die Verbindung ist derzeit nicht verfügbar. Bitte versuche es erneut.';

  @override
  String teamUpdateSuccessMessage(Object teamName) {
    return '$teamName wurde erfolgreich aktualisiert.';
  }

  @override
  String get teamNotFoundError =>
      'Dieses Team wurde nicht gefunden oder ist nicht mehr verfügbar.';

  @override
  String get teamNameLabel => 'Teamname';

  @override
  String get teamNameValidationMessage =>
      'Bitte gib einen Teamnamen mit mindestens 2 Zeichen ein.';

  @override
  String get teamNameLengthMessage =>
      'Der Teamname darf 80 Zeichen nicht überschreiten.';

  @override
  String get teamDescriptionLabel => 'Beschreibung';

  @override
  String get teamDescriptionValidationMessage =>
      'Die Beschreibung darf 1000 Zeichen nicht überschreiten.';

  @override
  String get teamOrganizationTypeLabel => 'Organisationstyp';

  @override
  String get teamLogoChooseAction => 'Logo wählen';

  @override
  String get teamLogoRemoveAction => 'Entfernen';

  @override
  String get teamLogoErrorTooLarge =>
      'Das Bild konnte nicht auf 50 KB verkleinert werden.';

  @override
  String get teamLogoErrorFormat => 'Dieses Bildformat wird nicht unterstützt.';

  @override
  String get teamLogoErrorLoad => 'Das Bild konnte nicht geladen werden.';

  @override
  String get teamVisibilityLabel => 'Sichtbarkeit';

  @override
  String get teamVisibilityPublic => 'Öffentlich';

  @override
  String get teamVisibilityPrivate => 'Privat';

  @override
  String get teamRecruitingFieldLabel => 'Aufnahme offen';

  @override
  String teamCreateSuccessMessage(Object teamName) {
    return '$teamName wurde erfolgreich erstellt.';
  }

  @override
  String get teamCreateError =>
      'Das Team konnte nicht erstellt werden. Bitte versuche es erneut.';

  @override
  String get teamCreatePermissionError =>
      'Du musst angemeldet sein, um ein Team zu erstellen.';

  @override
  String get teamCreateNetworkError =>
      'Die Verbindung ist derzeit nicht verfügbar. Bitte versuche es erneut.';

  @override
  String get teamDetailTitle => 'Ausgewähltes Team';

  @override
  String get activities => 'Aktivitäten';

  @override
  String get activitiesSummary => 'Trainingseinheiten, Open Play und Events.';

  @override
  String get activitiesPlaceholder =>
      'Aktivitäten und Anmeldungen werden hier verfügbar sein.';

  @override
  String get createActivityAction => 'Aktivität erstellen';

  @override
  String get createActivityTitle => 'Aktivität erstellen';

  @override
  String get activityTypeTraining => 'Training';

  @override
  String get activityTypeOpenPlay => 'Open Play';

  @override
  String get activityTypeAll => 'Alle';

  @override
  String get activityLabelType => 'Typ';

  @override
  String get activityLabelVisibility => 'Sichtbarkeit';

  @override
  String get activityLabelCity => 'Stadt';

  @override
  String get activityLabelMeetingPlace => 'Treffpunkt';

  @override
  String get activityLabelStartTime => 'Startzeit';

  @override
  String get activityLabelEndTime => 'Endzeit';

  @override
  String get activityLabelParticipantLimit => 'Teilnehmerlimit (optional)';

  @override
  String get activityLabelTeamOptional => 'Team (optional)';

  @override
  String get activityNoUpcoming => 'Keine anstehenden Aktivitäten gefunden.';

  @override
  String get learning => 'Lernen';

  @override
  String get learningSummary => 'Coaching-Insights und Einstiegsressourcen.';

  @override
  String get learningPlaceholder =>
      'Lernmaterialien und Coach-Resources werden hier verfügbar sein.';

  @override
  String get back => 'Zurück';

  @override
  String get playConnectCompete => 'Play. Connect. Compete.';

  @override
  String get homeGreeting =>
      'Finde Trainingseinheiten, lerne neue Mitspieler kennen und halte dein Baseball- und Softball-Netzwerk aktiv.';

  @override
  String get homeFeaturedTitle => 'Diese Woche auf dem Feld';

  @override
  String get homeFeaturedSummary =>
      'Open Play, lokale Teams und neue Community-Sessions warten auf dich.';

  @override
  String get openPlayCta => 'Open Play beitreten';

  @override
  String get openPlaySummary =>
      'Sieh, was in deiner Nähe passiert und mach mit.';

  @override
  String get viewTeamsAction => 'Teams ansehen';

  @override
  String get viewTeamsSummary => 'Entdecke Vereine, Kader und Team-Updates.';

  @override
  String get browseLearningAction => 'Lernen entdecken';

  @override
  String get browseLearningSummary =>
      'Lerne Drills, Session-Formate und Grundlagen kennen.';

  @override
  String get homeCommunitySummary => 'Community-Highlights';

  @override
  String get homeEmptyState =>
      'Es gibt noch keine Team- oder Aktivitäts-Updates. Sobald die Community Inhalte teilt, erscheinen sie hier.';

  @override
  String get appLanguageLabel => 'App-Sprache';

  @override
  String get appLanguageDescription =>
      'Wähle deine bevorzugte Sprache für die App-Oberfläche.';

  @override
  String get pageNotFound => 'Seite nicht gefunden';

  @override
  String get pageNotFoundSubtitle =>
      'Die angeforderte Seite konnte nicht gefunden werden.';

  @override
  String get loginTitle => 'Willkommen zurück';

  @override
  String get loginAction => 'Anmelden';

  @override
  String get createAccountAction => 'Konto erstellen';

  @override
  String get registerTitle => 'Dein Profil anlegen';

  @override
  String get registerAction => 'Registrieren';

  @override
  String get backToLoginAction => 'Zurück zur Anmeldung';

  @override
  String get displayNameLabel => 'Anzeigename';

  @override
  String get displayNameValidationMessage =>
      'Bitte gib einen Anzeigenamen mit mindestens 2 Zeichen ein.';

  @override
  String get emailLabel => 'E-Mail';

  @override
  String get emailValidationMessage => 'Bitte gib eine gültige E-Mail ein.';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get passwordValidationMessage =>
      'Das Passwort muss mindestens 6 Zeichen lang sein.';

  @override
  String get loading => 'Lädt';

  @override
  String get authInvalidEmail => 'Die E-Mail-Adresse ist ungültig.';

  @override
  String get authUserDisabled => 'Dieses Konto wurde deaktiviert.';

  @override
  String get authUserNotFound => 'Für diese E-Mail wurde kein Konto gefunden.';

  @override
  String get authWrongPassword => 'Das Passwort ist falsch.';

  @override
  String get authEmailAlreadyInUse => 'Diese E-Mail ist bereits registriert.';

  @override
  String get authWeakPassword => 'Bitte wähle ein stärkeres Passwort.';

  @override
  String get authGeneralError =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get googleSignInAction => 'Mit Google fortfahren';

  @override
  String get googleSignInError =>
      'Google-Anmeldung fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get googleSignInCancelled => 'Google-Anmeldung wurde abgebrochen.';

  @override
  String get orDivider => 'oder';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileEmptyState => 'Dein Profil ist noch nicht verfügbar.';

  @override
  String get profileLoadError => 'Profil konnte nicht geladen werden';

  @override
  String get editProfileTitle => 'Profil bearbeiten';

  @override
  String get saveProfileAction => 'Profil speichern';

  @override
  String get notAuthenticatedError => 'Du bist nicht angemeldet.';

  @override
  String get profileSaveError => 'Das Profil konnte nicht gespeichert werden.';

  @override
  String get countryCodeLabel => 'Land';

  @override
  String get cityLabel => 'Stadt';

  @override
  String get countryLabel => 'Land';

  @override
  String get locationLabel => 'Standort';

  @override
  String get locationSearchHint => 'Stadt oder Postleitzahl suchen';

  @override
  String get locationSearchAction => 'Standort wählen';

  @override
  String get languageLabel => 'Sprache';

  @override
  String get experienceLabel => 'Erfahrung';

  @override
  String get bioLabel => 'Über dich';

  @override
  String get countryCodeValidationMessage =>
      'Ländercodes müssen 2 Buchstaben lang sein, zum Beispiel DE oder US.';

  @override
  String get bioValidationMessage =>
      'Die Biografie darf 300 Zeichen nicht überschreiten.';

  @override
  String get displayNameUniqueError =>
      'Dieser Anzeigename ist bereits vergeben. Bitte wähle einen anderen.';

  @override
  String get avatarLabel => 'Profilbild';

  @override
  String get avatarChangeAction => 'Foto ändern';

  @override
  String get avatarRemoveAction => 'Foto entfernen';

  @override
  String get avatarCameraAction => 'Foto aufnehmen';

  @override
  String get avatarGalleryAction => 'Aus Galerie wählen';

  @override
  String get avatarLoading => 'Foto wird hochgeladen...';

  @override
  String get avatarError =>
      'Foto konnte nicht hochgeladen werden. Bitte versuche es erneut.';

  @override
  String get avatarFormatError => 'Nur JPG, PNG und WebP Bilder sind erlaubt.';

  @override
  String get avatarSizeError => 'Das Bild darf maximal 5 MB groß sein.';

  @override
  String get logoutAction => 'Abmelden';

  @override
  String get communitiesTitle => 'Communitys';

  @override
  String get createCommunityAction => 'Community erstellen';

  @override
  String get join => 'Beitreten';

  @override
  String get leave => 'Verlassen';

  @override
  String get joinedCommunity => 'Beigetreten';

  @override
  String get leftCommunity => 'Verlassen';

  @override
  String get joinCommunityError => 'Beitritt fehlgeschlagen';

  @override
  String get leaveCommunityError => 'Verlassen fehlgeschlagen';

  @override
  String get leaveCommunityConfirm => 'Community verlassen?';

  @override
  String leaveCommunityConfirmMessage(Object communityName) {
    return 'Möchtest du $communityName wirklich verlassen?';
  }

  @override
  String get communitiesEmptyState =>
      'Noch keine Communitys. Erstelle eine oder trete einer bei!';

  @override
  String get members => 'Mitglieder';

  @override
  String get communityTypeSport => 'Sport';

  @override
  String get communityTypeRegion => 'Region';

  @override
  String get communityTypeCustom => 'Custom';

  @override
  String get communityNameLabel => 'Community-Name';

  @override
  String get communityDescriptionLabel => 'Beschreibung';

  @override
  String get communityTypeLabel => 'Typ';

  @override
  String get communitySportLabel => 'Sportart';

  @override
  String get communityRegionLabel => 'Region';

  @override
  String get communityCountryLabel => 'Land';

  @override
  String get communityCityLabel => 'Stadt';

  @override
  String get communityIsPublicLabel => 'Öffentliche Community';

  @override
  String get communityCreateAction => 'Erstellen';

  @override
  String get communityCreated => 'Community erstellt';

  @override
  String get communityCreateError => 'Community konnte nicht erstellt werden';

  @override
  String get requiredField => 'Dieses Feld ist erforderlich';

  @override
  String get nameTooShort => 'Name muss mindestens 3 Zeichen lang sein';

  @override
  String get searchHint => 'Suchen...';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get roleLabel => 'Rolle';

  @override
  String get roleUser => 'Benutzer';

  @override
  String get roleTeamAdmin => 'Team-Admin';

  @override
  String get roleCommunityAdmin => 'Community-Admin';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get userRoleLabel => 'Benutzerrolle';

  @override
  String get assignRoleAction => 'Rolle zuweisen';

  @override
  String get roleUpdated => 'Rolle aktualisiert';

  @override
  String get roleUpdateError => 'Rolle konnte nicht aktualisiert werden';

  @override
  String get insufficientPermissions => 'Unzureichende Berechtigungen';

  @override
  String get adminManagementTitle => 'Admin-Verwaltung';

  @override
  String get noUsersWithRole => 'Keine Benutzer mit Rolle';

  @override
  String get editAction => 'Bearbeiten';

  @override
  String get communityUpdated => 'Community aktualisiert';

  @override
  String get retryAction => 'Erneut versuchen';

  @override
  String get teamTabInfo => 'Info';

  @override
  String get teamTabTraining => 'Training';

  @override
  String get teamTabMembers => 'Mitglieder';

  @override
  String get teamTabMessages => 'Nachrichten';

  @override
  String get teamInfoTitle => 'Teaminformationen';

  @override
  String get teamTrainingTitle => 'Trainingszeiten';

  @override
  String get teamTrainingAddTitle => 'Trainingszeit hinzufügen';

  @override
  String get teamTrainingEditTitle => 'Trainingszeit bearbeiten';

  @override
  String get teamTrainingAddAction => 'Training hinzufügen';

  @override
  String get teamTrainingEmptyState => 'Noch keine Trainingszeiten.';

  @override
  String get teamTrainingDayLabel => 'Tag';

  @override
  String get teamTrainingToLabel => 'bis';

  @override
  String get teamTrainingLocationLabel => 'Ort';

  @override
  String get teamTrainingNotesLabel => 'Notizen';

  @override
  String get teamTrainingDeleteTitle => 'Trainingszeit löschen?';

  @override
  String get teamTrainingDeleteContent =>
      'Diese Trainingszeit wird dauerhaft gelöscht.';

  @override
  String get teamMembersTitle => 'Teammitglieder';

  @override
  String get teamMemberAddTitle => 'Mitglied hinzufügen';

  @override
  String get teamMemberAddAction => 'Mitglied hinzufügen';

  @override
  String get teamMemberEmailLabel => 'E-Mail';

  @override
  String get teamMemberRoleLabel => 'Rolle';

  @override
  String get teamMembersEmptyState => 'Noch keine Mitglieder.';

  @override
  String get teamMemberRemoveTitle => 'Mitglied entfernen?';

  @override
  String get teamMemberRemoveContent =>
      'Möchtest du dieses Mitglied wirklich entfernen?';

  @override
  String get teamMemberRemoveAction => 'Entfernen';

  @override
  String get teamMessagePlaceholder => 'Nachricht schreiben...';

  @override
  String get teamMessageEditTitle => 'Nachricht bearbeiten';

  @override
  String get teamMessageEditLabel => 'Nachricht';

  @override
  String get teamMessageDeleteTitle => 'Nachricht löschen?';

  @override
  String get teamMessageDeleteContent =>
      'Diese Nachricht wird dauerhaft gelöscht.';

  @override
  String get teamMessageEditedLabel => 'bearbeitet';

  @override
  String get teamCityLabel => 'Stadt';

  @override
  String get teamCountryLabel => 'Land';

  @override
  String get teamTypeTeam => 'Team';

  @override
  String get teamTypeClub => 'Verein';

  @override
  String teamCountryLoadError(Object error) {
    return 'Fehler beim Laden der Länder: $error';
  }

  @override
  String get teamNoCountriesFound => 'Keine Länder gefunden';

  @override
  String get teamMessageSendAction => 'Senden';

  @override
  String get cancelAction => 'Abbrechen';

  @override
  String get saveAction => 'Speichern';

  @override
  String get deleteAction => 'Löschen';

  @override
  String get inviteAction => 'Einladen';

  @override
  String get removeAction => 'Entfernen';

  @override
  String get profileInterestsLabel => 'Interessen';

  @override
  String get profileInterestsHint => 'Wähle deine Interessen aus';

  @override
  String get profileInterestsSave => 'Interessen speichern';

  @override
  String get profileInterestsSaving => 'Wird gespeichert…';

  @override
  String get profileInterestsError =>
      'Interessen konnten nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get profileInterestsSuccess => 'Interessen gespeichert.';
}
