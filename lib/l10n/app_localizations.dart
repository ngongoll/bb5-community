import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('de'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Diamond Community'**
  String get appName;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the Diamond Community'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover teams, activities and learning resources in one place.'**
  String get welcomeSubtitle;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick access'**
  String get quickAccess;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @communitySummary.
  ///
  /// In en, this message translates to:
  /// **'Updates, conversations and local baseball & softball networks.'**
  String get communitySummary;

  /// No description provided for @communityPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Community updates and conversations are on the way.'**
  String get communityPlaceholder;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @discover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discover;

  /// No description provided for @communities.
  ///
  /// In en, this message translates to:
  /// **'Communities'**
  String get communities;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationEmptyState.
  ///
  /// In en, this message translates to:
  /// **'You do not have any notifications yet.'**
  String get notificationEmptyState;

  /// No description provided for @teams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get teams;

  /// No description provided for @teamsSummary.
  ///
  /// In en, this message translates to:
  /// **'Manage clubs, memberships and team planning.'**
  String get teamsSummary;

  /// No description provided for @teamsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Team pages and membership management will be available here.'**
  String get teamsPlaceholder;

  /// No description provided for @teamsPageDescription.
  ///
  /// In en, this message translates to:
  /// **'Discover existing baseball and softball teams or create your own.'**
  String get teamsPageDescription;

  /// No description provided for @myTeamsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'My teams'**
  String get myTeamsSectionTitle;

  /// No description provided for @myTeamsSignedOutMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view and manage your teams.'**
  String get myTeamsSignedOutMessage;

  /// No description provided for @myTeamsEmptyState.
  ///
  /// In en, this message translates to:
  /// **'You have not created any teams yet.'**
  String get myTeamsEmptyState;

  /// No description provided for @myTeamsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your teams.'**
  String get myTeamsLoadError;

  /// No description provided for @myTeamsRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get myTeamsRetryAction;

  /// No description provided for @teamOwnerBadge.
  ///
  /// In en, this message translates to:
  /// **'Your team'**
  String get teamOwnerBadge;

  /// No description provided for @createYourFirstTeamAction.
  ///
  /// In en, this message translates to:
  /// **'Create your first team'**
  String get createYourFirstTeamAction;

  /// No description provided for @discoverTeamsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover teams'**
  String get discoverTeamsSectionTitle;

  /// No description provided for @teamSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search teams'**
  String get teamSearchHint;

  /// No description provided for @cityFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Filter by city'**
  String get cityFilterHint;

  /// No description provided for @countryFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Filter by country'**
  String get countryFilterHint;

  /// No description provided for @teamEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No public teams match your current filters.'**
  String get teamEmptyState;

  /// No description provided for @teamLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load teams'**
  String get teamLoadError;

  /// No description provided for @teamRecruitingOpen.
  ///
  /// In en, this message translates to:
  /// **'Open to join'**
  String get teamRecruitingOpen;

  /// No description provided for @teamRecruitingClosed.
  ///
  /// In en, this message translates to:
  /// **'Currently not recruiting'**
  String get teamRecruitingClosed;

  /// No description provided for @createTeamAction.
  ///
  /// In en, this message translates to:
  /// **'Create team'**
  String get createTeamAction;

  /// No description provided for @createTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Create team'**
  String get createTeamTitle;

  /// No description provided for @editTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit team'**
  String get editTeamTitle;

  /// No description provided for @saveTeamAction.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveTeamAction;

  /// No description provided for @teamEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit team'**
  String get teamEditAction;

  /// No description provided for @teamDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete team'**
  String get teamDeleteAction;

  /// No description provided for @teamDeleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete team?'**
  String get teamDeleteDialogTitle;

  /// No description provided for @teamDeleteDialogContent.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete {teamName}. This action cannot be undone.'**
  String teamDeleteDialogContent(Object teamName);

  /// No description provided for @teamDeleteConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get teamDeleteConfirmAction;

  /// No description provided for @teamDeleteCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get teamDeleteCancelAction;

  /// No description provided for @teamDeleteError.
  ///
  /// In en, this message translates to:
  /// **'The team could not be deleted. Please try again.'**
  String get teamDeleteError;

  /// No description provided for @teamUpdateError.
  ///
  /// In en, this message translates to:
  /// **'The team could not be updated. Please try again.'**
  String get teamUpdateError;

  /// No description provided for @teamUpdatePermissionError.
  ///
  /// In en, this message translates to:
  /// **'You can only edit your own team.'**
  String get teamUpdatePermissionError;

  /// No description provided for @teamUpdateNetworkError.
  ///
  /// In en, this message translates to:
  /// **'The connection is unavailable. Please try again.'**
  String get teamUpdateNetworkError;

  /// No description provided for @teamUpdateSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'{teamName} was updated successfully.'**
  String teamUpdateSuccessMessage(Object teamName);

  /// No description provided for @teamNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'This team could not be found or is no longer available.'**
  String get teamNotFoundError;

  /// No description provided for @teamNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Team name'**
  String get teamNameLabel;

  /// No description provided for @teamNameValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a team name with at least 2 characters.'**
  String get teamNameValidationMessage;

  /// No description provided for @teamNameLengthMessage.
  ///
  /// In en, this message translates to:
  /// **'Team name must not exceed 80 characters.'**
  String get teamNameLengthMessage;

  /// No description provided for @teamDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get teamDescriptionLabel;

  /// No description provided for @teamDescriptionValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'Description must not exceed 1000 characters.'**
  String get teamDescriptionValidationMessage;

  /// No description provided for @teamOrganizationTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Organization type'**
  String get teamOrganizationTypeLabel;

  /// No description provided for @teamLogoChooseAction.
  ///
  /// In en, this message translates to:
  /// **'Choose logo'**
  String get teamLogoChooseAction;

  /// No description provided for @teamLogoRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get teamLogoRemoveAction;

  /// No description provided for @teamLogoErrorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The image could not be reduced to 50 KB.'**
  String get teamLogoErrorTooLarge;

  /// No description provided for @teamLogoErrorFormat.
  ///
  /// In en, this message translates to:
  /// **'This image format is not supported.'**
  String get teamLogoErrorFormat;

  /// No description provided for @teamLogoErrorLoad.
  ///
  /// In en, this message translates to:
  /// **'The image could not be loaded.'**
  String get teamLogoErrorLoad;

  /// No description provided for @teamVisibilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get teamVisibilityLabel;

  /// No description provided for @teamVisibilityPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get teamVisibilityPublic;

  /// No description provided for @teamVisibilityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get teamVisibilityPrivate;

  /// No description provided for @teamRecruitingFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Recruiting enabled'**
  String get teamRecruitingFieldLabel;

  /// No description provided for @teamCreateSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'{teamName} was created successfully.'**
  String teamCreateSuccessMessage(Object teamName);

  /// No description provided for @teamCreateError.
  ///
  /// In en, this message translates to:
  /// **'The team could not be created. Please try again.'**
  String get teamCreateError;

  /// No description provided for @teamCreatePermissionError.
  ///
  /// In en, this message translates to:
  /// **'You need to be signed in to create a team.'**
  String get teamCreatePermissionError;

  /// No description provided for @teamCreateNetworkError.
  ///
  /// In en, this message translates to:
  /// **'The connection is unavailable. Please try again.'**
  String get teamCreateNetworkError;

  /// No description provided for @teamDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Selected team'**
  String get teamDetailTitle;

  /// No description provided for @activities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activities;

  /// No description provided for @activitiesSummary.
  ///
  /// In en, this message translates to:
  /// **'Training sessions, open play and events.'**
  String get activitiesSummary;

  /// No description provided for @activitiesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Activities and event registration will be available here.'**
  String get activitiesPlaceholder;

  /// No description provided for @createActivityAction.
  ///
  /// In en, this message translates to:
  /// **'Create activity'**
  String get createActivityAction;

  /// No description provided for @createActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Create activity'**
  String get createActivityTitle;

  /// No description provided for @activityTypeTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get activityTypeTraining;

  /// No description provided for @activityTypeOpenPlay.
  ///
  /// In en, this message translates to:
  /// **'Open Play'**
  String get activityTypeOpenPlay;

  /// No description provided for @activityTypeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get activityTypeAll;

  /// No description provided for @activityLabelType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get activityLabelType;

  /// No description provided for @activityLabelVisibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get activityLabelVisibility;

  /// No description provided for @activityLabelCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get activityLabelCity;

  /// No description provided for @activityLabelMeetingPlace.
  ///
  /// In en, this message translates to:
  /// **'Meeting place'**
  String get activityLabelMeetingPlace;

  /// No description provided for @activityLabelStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get activityLabelStartTime;

  /// No description provided for @activityLabelEndTime.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get activityLabelEndTime;

  /// No description provided for @activityLabelParticipantLimit.
  ///
  /// In en, this message translates to:
  /// **'Participant limit (optional)'**
  String get activityLabelParticipantLimit;

  /// No description provided for @activityLabelTeamOptional.
  ///
  /// In en, this message translates to:
  /// **'Team (optional)'**
  String get activityLabelTeamOptional;

  /// No description provided for @activityNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming activities found.'**
  String get activityNoUpcoming;

  /// No description provided for @learning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get learning;

  /// No description provided for @learningSummary.
  ///
  /// In en, this message translates to:
  /// **'Coaching insights and beginner resources.'**
  String get learningSummary;

  /// No description provided for @learningPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Learning resources and coach materials will be available here.'**
  String get learningPlaceholder;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @playConnectCompete.
  ///
  /// In en, this message translates to:
  /// **'Play. Connect. Compete.'**
  String get playConnectCompete;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Find training sessions, meet new teammates, and keep your baseball & softball circle active.'**
  String get homeGreeting;

  /// No description provided for @homeFeaturedTitle.
  ///
  /// In en, this message translates to:
  /// **'This week on the field'**
  String get homeFeaturedTitle;

  /// No description provided for @homeFeaturedSummary.
  ///
  /// In en, this message translates to:
  /// **'Open play, local teams, and fresh community sessions are ready when you are.'**
  String get homeFeaturedSummary;

  /// No description provided for @openPlayCta.
  ///
  /// In en, this message translates to:
  /// **'Join open play'**
  String get openPlayCta;

  /// No description provided for @openPlaySummary.
  ///
  /// In en, this message translates to:
  /// **'See what is happening nearby and get involved.'**
  String get openPlaySummary;

  /// No description provided for @viewTeamsAction.
  ///
  /// In en, this message translates to:
  /// **'View teams'**
  String get viewTeamsAction;

  /// No description provided for @viewTeamsSummary.
  ///
  /// In en, this message translates to:
  /// **'Explore clubs, rosters, and team updates.'**
  String get viewTeamsSummary;

  /// No description provided for @browseLearningAction.
  ///
  /// In en, this message translates to:
  /// **'Browse learning'**
  String get browseLearningAction;

  /// No description provided for @browseLearningSummary.
  ///
  /// In en, this message translates to:
  /// **'Study drills, sessions, and beginner resources.'**
  String get browseLearningSummary;

  /// No description provided for @homeCommunitySummary.
  ///
  /// In en, this message translates to:
  /// **'Community highlights'**
  String get homeCommunitySummary;

  /// No description provided for @homeEmptyState.
  ///
  /// In en, this message translates to:
  /// **'There are no team or activity updates yet. Once the community starts sharing, they will appear here.'**
  String get homeEmptyState;

  /// No description provided for @appLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguageLabel;

  /// No description provided for @appLanguageDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language for the app interface.'**
  String get appLanguageDescription;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @pageNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The requested page could not be found.'**
  String get pageNotFoundSubtitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginAction.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginAction;

  /// No description provided for @createAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccountAction;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your profile'**
  String get registerTitle;

  /// No description provided for @registerAction.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerAction;

  /// No description provided for @backToLoginAction.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get backToLoginAction;

  /// No description provided for @displayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayNameLabel;

  /// No description provided for @displayNameValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a display name with at least 2 characters.'**
  String get displayNameValidationMessage;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get emailValidationMessage;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least 6 characters.'**
  String get passwordValidationMessage;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'The email address is invalid.'**
  String get authInvalidEmail;

  /// No description provided for @authUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authUserDisabled;

  /// No description provided for @authUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account was found for this email.'**
  String get authUserNotFound;

  /// No description provided for @authWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is incorrect.'**
  String get authWrongPassword;

  /// No description provided for @authEmailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered.'**
  String get authEmailAlreadyInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Please choose a stronger password.'**
  String get authWeakPassword;

  /// No description provided for @authGeneralError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authGeneralError;

  /// No description provided for @googleSignInAction.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get googleSignInAction;

  /// No description provided for @googleSignInError.
  ///
  /// In en, this message translates to:
  /// **'Google Sign-In failed. Please try again.'**
  String get googleSignInError;

  /// No description provided for @googleSignInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Google Sign-In was cancelled.'**
  String get googleSignInCancelled;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileEmptyState.
  ///
  /// In en, this message translates to:
  /// **'Your profile is not available yet.'**
  String get profileEmptyState;

  /// No description provided for @profileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your profile'**
  String get profileLoadError;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @saveProfileAction.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get saveProfileAction;

  /// No description provided for @notAuthenticatedError.
  ///
  /// In en, this message translates to:
  /// **'You are not logged in.'**
  String get notAuthenticatedError;

  /// No description provided for @profileSaveError.
  ///
  /// In en, this message translates to:
  /// **'Profile could not be saved.'**
  String get profileSaveError;

  /// No description provided for @countryCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryCodeLabel;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @countryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryLabel;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @locationSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for city or postal code'**
  String get locationSearchHint;

  /// No description provided for @locationSearchAction.
  ///
  /// In en, this message translates to:
  /// **'Select location'**
  String get locationSearchAction;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @experienceLabel.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experienceLabel;

  /// No description provided for @bioLabel.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get bioLabel;

  /// No description provided for @countryCodeValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'Country codes must be 2 letters, for example DE or US.'**
  String get countryCodeValidationMessage;

  /// No description provided for @bioValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'The bio must not exceed 300 characters.'**
  String get bioValidationMessage;

  /// No description provided for @displayNameUniqueError.
  ///
  /// In en, this message translates to:
  /// **'This display name is already taken. Please choose another.'**
  String get displayNameUniqueError;

  /// No description provided for @avatarLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile picture'**
  String get avatarLabel;

  /// No description provided for @avatarChangeAction.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get avatarChangeAction;

  /// No description provided for @avatarRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get avatarRemoveAction;

  /// No description provided for @avatarCameraAction.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get avatarCameraAction;

  /// No description provided for @avatarGalleryAction.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get avatarGalleryAction;

  /// No description provided for @avatarLoading.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo...'**
  String get avatarLoading;

  /// No description provided for @avatarError.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload photo. Please try again.'**
  String get avatarError;

  /// No description provided for @avatarFormatError.
  ///
  /// In en, this message translates to:
  /// **'Only JPG, PNG, and WebP images are allowed.'**
  String get avatarFormatError;

  /// No description provided for @avatarSizeError.
  ///
  /// In en, this message translates to:
  /// **'Image must be smaller than 5 MB.'**
  String get avatarSizeError;

  /// No description provided for @logoutAction.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutAction;

  /// No description provided for @communitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Communities'**
  String get communitiesTitle;

  /// No description provided for @createCommunityAction.
  ///
  /// In en, this message translates to:
  /// **'Create community'**
  String get createCommunityAction;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @joinedCommunity.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get joinedCommunity;

  /// No description provided for @leftCommunity.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get leftCommunity;

  /// No description provided for @joinCommunityError.
  ///
  /// In en, this message translates to:
  /// **'Failed to join community'**
  String get joinCommunityError;

  /// No description provided for @leaveCommunityError.
  ///
  /// In en, this message translates to:
  /// **'Failed to leave community'**
  String get leaveCommunityError;

  /// No description provided for @leaveCommunityConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave community?'**
  String get leaveCommunityConfirm;

  /// No description provided for @leaveCommunityConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to leave {communityName}?'**
  String leaveCommunityConfirmMessage(Object communityName);

  /// No description provided for @communitiesEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No communities yet. Create or join one!'**
  String get communitiesEmptyState;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'members'**
  String get members;

  /// No description provided for @communityTypeSport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get communityTypeSport;

  /// No description provided for @communityTypeRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get communityTypeRegion;

  /// No description provided for @communityTypeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get communityTypeCustom;

  /// No description provided for @communityNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Community name'**
  String get communityNameLabel;

  /// No description provided for @communityDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get communityDescriptionLabel;

  /// No description provided for @communityTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get communityTypeLabel;

  /// No description provided for @communitySportLabel.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get communitySportLabel;

  /// No description provided for @communityRegionLabel.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get communityRegionLabel;

  /// No description provided for @communityCountryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get communityCountryLabel;

  /// No description provided for @communityCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get communityCityLabel;

  /// No description provided for @communityIsPublicLabel.
  ///
  /// In en, this message translates to:
  /// **'Public community'**
  String get communityIsPublicLabel;

  /// No description provided for @communityCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get communityCreateAction;

  /// No description provided for @communityCreated.
  ///
  /// In en, this message translates to:
  /// **'Community created'**
  String get communityCreated;

  /// No description provided for @communityCreateError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create community'**
  String get communityCreateError;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @nameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 3 characters'**
  String get nameTooShort;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchHint;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleLabel;

  /// No description provided for @roleUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get roleUser;

  /// No description provided for @roleTeamAdmin.
  ///
  /// In en, this message translates to:
  /// **'Team Admin'**
  String get roleTeamAdmin;

  /// No description provided for @roleCommunityAdmin.
  ///
  /// In en, this message translates to:
  /// **'Community Admin'**
  String get roleCommunityAdmin;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @userRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'User Role'**
  String get userRoleLabel;

  /// No description provided for @assignRoleAction.
  ///
  /// In en, this message translates to:
  /// **'Assign role'**
  String get assignRoleAction;

  /// No description provided for @roleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Role updated'**
  String get roleUpdated;

  /// No description provided for @roleUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update role'**
  String get roleUpdateError;

  /// No description provided for @insufficientPermissions.
  ///
  /// In en, this message translates to:
  /// **'Insufficient permissions'**
  String get insufficientPermissions;

  /// No description provided for @adminManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin Management'**
  String get adminManagementTitle;

  /// No description provided for @noUsersWithRole.
  ///
  /// In en, this message translates to:
  /// **'No users with role'**
  String get noUsersWithRole;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @communityUpdated.
  ///
  /// In en, this message translates to:
  /// **'Community updated'**
  String get communityUpdated;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @teamTabInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get teamTabInfo;

  /// No description provided for @teamTabTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get teamTabTraining;

  /// No description provided for @teamTabMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get teamTabMembers;

  /// No description provided for @teamTabMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get teamTabMessages;

  /// No description provided for @teamInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Team information'**
  String get teamInfoTitle;

  /// No description provided for @teamTrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'Training times'**
  String get teamTrainingTitle;

  /// No description provided for @teamTrainingAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add training time'**
  String get teamTrainingAddTitle;

  /// No description provided for @teamTrainingEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit training time'**
  String get teamTrainingEditTitle;

  /// No description provided for @teamTrainingAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add training'**
  String get teamTrainingAddAction;

  /// No description provided for @teamTrainingEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No training times yet.'**
  String get teamTrainingEmptyState;

  /// No description provided for @teamTrainingDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get teamTrainingDayLabel;

  /// No description provided for @teamTrainingToLabel.
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get teamTrainingToLabel;

  /// No description provided for @teamTrainingLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get teamTrainingLocationLabel;

  /// No description provided for @teamTrainingNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get teamTrainingNotesLabel;

  /// No description provided for @teamTrainingDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete training?'**
  String get teamTrainingDeleteTitle;

  /// No description provided for @teamTrainingDeleteContent.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete this training time.'**
  String get teamTrainingDeleteContent;

  /// No description provided for @teamMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Team members'**
  String get teamMembersTitle;

  /// No description provided for @teamMemberAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get teamMemberAddTitle;

  /// No description provided for @teamMemberAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get teamMemberAddAction;

  /// No description provided for @teamMemberEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get teamMemberEmailLabel;

  /// No description provided for @teamMemberRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get teamMemberRoleLabel;

  /// No description provided for @teamMembersEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No members yet.'**
  String get teamMembersEmptyState;

  /// No description provided for @teamMemberRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove member?'**
  String get teamMemberRemoveTitle;

  /// No description provided for @teamMemberRemoveContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this member?'**
  String get teamMemberRemoveContent;

  /// No description provided for @teamMemberRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get teamMemberRemoveAction;

  /// No description provided for @teamMessagePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write a message...'**
  String get teamMessagePlaceholder;

  /// No description provided for @teamMessageEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit message'**
  String get teamMessageEditTitle;

  /// No description provided for @teamMessageEditLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get teamMessageEditLabel;

  /// No description provided for @teamMessageDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete message?'**
  String get teamMessageDeleteTitle;

  /// No description provided for @teamMessageDeleteContent.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete this message.'**
  String get teamMessageDeleteContent;

  /// No description provided for @teamMessageEditedLabel.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get teamMessageEditedLabel;

  /// No description provided for @teamCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get teamCityLabel;

  /// No description provided for @teamCountryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get teamCountryLabel;

  /// No description provided for @teamTypeTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get teamTypeTeam;

  /// No description provided for @teamTypeClub.
  ///
  /// In en, this message translates to:
  /// **'Club'**
  String get teamTypeClub;

  /// No description provided for @teamCountryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Error loading countries: {error}'**
  String teamCountryLoadError(Object error);

  /// No description provided for @teamNoCountriesFound.
  ///
  /// In en, this message translates to:
  /// **'No countries found'**
  String get teamNoCountriesFound;

  /// No description provided for @teamMessageSendAction.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get teamMessageSendAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @inviteAction.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get inviteAction;

  /// No description provided for @removeAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAction;

  /// No description provided for @profileInterestsLabel.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get profileInterestsLabel;

  /// No description provided for @profileInterestsHint.
  ///
  /// In en, this message translates to:
  /// **'Select your interests'**
  String get profileInterestsHint;

  /// No description provided for @profileInterestsSave.
  ///
  /// In en, this message translates to:
  /// **'Save interests'**
  String get profileInterestsSave;

  /// No description provided for @profileInterestsSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get profileInterestsSaving;

  /// No description provided for @profileInterestsError.
  ///
  /// In en, this message translates to:
  /// **'Failed to save interests. Please try again.'**
  String get profileInterestsError;

  /// No description provided for @profileInterestsSuccess.
  ///
  /// In en, this message translates to:
  /// **'Interests saved.'**
  String get profileInterestsSuccess;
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
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
