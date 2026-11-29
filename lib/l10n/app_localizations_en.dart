// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Diamond Community';

  @override
  String get welcomeTitle => 'Welcome to the Diamond Community';

  @override
  String get welcomeSubtitle =>
      'Discover teams, activities and learning resources in one place.';

  @override
  String get quickAccess => 'Quick access';

  @override
  String get community => 'Community';

  @override
  String get communitySummary =>
      'Updates, conversations and local baseball & softball networks.';

  @override
  String get communityPlaceholder =>
      'Community updates and conversations are on the way.';

  @override
  String get home => 'Home';

  @override
  String get discover => 'Discover';

  @override
  String get communities => 'Communities';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationEmptyState => 'You do not have any notifications yet.';

  @override
  String get teams => 'Teams';

  @override
  String get teamsSummary => 'Manage clubs, memberships and team planning.';

  @override
  String get teamsPlaceholder =>
      'Team pages and membership management will be available here.';

  @override
  String get teamsPageDescription =>
      'Discover existing baseball and softball teams or create your own.';

  @override
  String get myTeamsSectionTitle => 'My teams';

  @override
  String get myTeamsSignedOutMessage =>
      'Sign in to view and manage your teams.';

  @override
  String get myTeamsEmptyState => 'You have not created any teams yet.';

  @override
  String get myTeamsLoadError => 'Unable to load your teams.';

  @override
  String get myTeamsRetryAction => 'Try again';

  @override
  String get teamOwnerBadge => 'Your team';

  @override
  String get createYourFirstTeamAction => 'Create your first team';

  @override
  String get discoverTeamsSectionTitle => 'Discover teams';

  @override
  String get teamSearchHint => 'Search teams';

  @override
  String get cityFilterHint => 'Filter by city';

  @override
  String get countryFilterHint => 'Filter by country';

  @override
  String get teamEmptyState => 'No public teams match your current filters.';

  @override
  String get teamLoadError => 'Unable to load teams';

  @override
  String get teamRecruitingOpen => 'Open to join';

  @override
  String get teamRecruitingClosed => 'Currently not recruiting';

  @override
  String get createTeamAction => 'Create team';

  @override
  String get createTeamTitle => 'Create team';

  @override
  String get editTeamTitle => 'Edit team';

  @override
  String get saveTeamAction => 'Save changes';

  @override
  String get teamEditAction => 'Edit team';

  @override
  String get teamDeleteAction => 'Delete team';

  @override
  String get teamDeleteDialogTitle => 'Delete team?';

  @override
  String teamDeleteDialogContent(Object teamName) {
    return 'This will permanently delete $teamName. This action cannot be undone.';
  }

  @override
  String get teamDeleteConfirmAction => 'Delete';

  @override
  String get teamDeleteCancelAction => 'Cancel';

  @override
  String get teamDeleteError =>
      'The team could not be deleted. Please try again.';

  @override
  String get teamUpdateError =>
      'The team could not be updated. Please try again.';

  @override
  String get teamUpdatePermissionError => 'You can only edit your own team.';

  @override
  String get teamUpdateNetworkError =>
      'The connection is unavailable. Please try again.';

  @override
  String teamUpdateSuccessMessage(Object teamName) {
    return '$teamName was updated successfully.';
  }

  @override
  String get teamNotFoundError =>
      'This team could not be found or is no longer available.';

  @override
  String get teamNameLabel => 'Team name';

  @override
  String get teamNameValidationMessage =>
      'Please enter a team name with at least 2 characters.';

  @override
  String get teamNameLengthMessage =>
      'Team name must not exceed 80 characters.';

  @override
  String get teamDescriptionLabel => 'Description';

  @override
  String get teamDescriptionValidationMessage =>
      'Description must not exceed 1000 characters.';

  @override
  String get teamOrganizationTypeLabel => 'Organization type';

  @override
  String get teamLogoChooseAction => 'Choose logo';

  @override
  String get teamLogoRemoveAction => 'Remove';

  @override
  String get teamLogoErrorTooLarge =>
      'The image could not be reduced to 50 KB.';

  @override
  String get teamLogoErrorFormat => 'This image format is not supported.';

  @override
  String get teamLogoErrorLoad => 'The image could not be loaded.';

  @override
  String get teamVisibilityLabel => 'Visibility';

  @override
  String get teamVisibilityPublic => 'Public';

  @override
  String get teamVisibilityPrivate => 'Private';

  @override
  String get teamRecruitingFieldLabel => 'Recruiting enabled';

  @override
  String teamCreateSuccessMessage(Object teamName) {
    return '$teamName was created successfully.';
  }

  @override
  String get teamCreateError =>
      'The team could not be created. Please try again.';

  @override
  String get teamCreatePermissionError =>
      'You need to be signed in to create a team.';

  @override
  String get teamCreateNetworkError =>
      'The connection is unavailable. Please try again.';

  @override
  String get teamDetailTitle => 'Selected team';

  @override
  String get activities => 'Activities';

  @override
  String get activitiesSummary => 'Training sessions, open play and events.';

  @override
  String get activitiesPlaceholder =>
      'Activities and event registration will be available here.';

  @override
  String get createActivityAction => 'Create activity';

  @override
  String get createActivityTitle => 'Create activity';

  @override
  String get activityTypeTraining => 'Training';

  @override
  String get activityTypeOpenPlay => 'Open Play';

  @override
  String get activityTypeAll => 'All';

  @override
  String get activityLabelType => 'Type';

  @override
  String get activityLabelVisibility => 'Visibility';

  @override
  String get activityLabelCity => 'City';

  @override
  String get activityLabelMeetingPlace => 'Meeting place';

  @override
  String get activityLabelStartTime => 'Start time';

  @override
  String get activityLabelEndTime => 'End time';

  @override
  String get activityLabelParticipantLimit => 'Participant limit (optional)';

  @override
  String get activityLabelTeamOptional => 'Team (optional)';

  @override
  String get activityNoUpcoming => 'No upcoming activities found.';

  @override
  String get learning => 'Learning';

  @override
  String get learningSummary => 'Coaching insights and beginner resources.';

  @override
  String get learningPlaceholder =>
      'Learning resources and coach materials will be available here.';

  @override
  String get back => 'Back';

  @override
  String get playConnectCompete => 'Play. Connect. Compete.';

  @override
  String get homeGreeting =>
      'Find training sessions, meet new teammates, and keep your baseball & softball circle active.';

  @override
  String get homeFeaturedTitle => 'This week on the field';

  @override
  String get homeFeaturedSummary =>
      'Open play, local teams, and fresh community sessions are ready when you are.';

  @override
  String get openPlayCta => 'Join open play';

  @override
  String get openPlaySummary =>
      'See what is happening nearby and get involved.';

  @override
  String get viewTeamsAction => 'View teams';

  @override
  String get viewTeamsSummary => 'Explore clubs, rosters, and team updates.';

  @override
  String get browseLearningAction => 'Browse learning';

  @override
  String get browseLearningSummary =>
      'Study drills, sessions, and beginner resources.';

  @override
  String get homeCommunitySummary => 'Community highlights';

  @override
  String get homeEmptyState =>
      'There are no team or activity updates yet. Once the community starts sharing, they will appear here.';

  @override
  String get appLanguageLabel => 'App language';

  @override
  String get appLanguageDescription =>
      'Choose your preferred language for the app interface.';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get pageNotFoundSubtitle => 'The requested page could not be found.';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginAction => 'Log in';

  @override
  String get createAccountAction => 'Create an account';

  @override
  String get registerTitle => 'Create your profile';

  @override
  String get registerAction => 'Register';

  @override
  String get backToLoginAction => 'Back to login';

  @override
  String get displayNameLabel => 'Display name';

  @override
  String get displayNameValidationMessage =>
      'Please enter a display name with at least 2 characters.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailValidationMessage => 'Please enter a valid email address.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordValidationMessage =>
      'Password must contain at least 6 characters.';

  @override
  String get loading => 'Loading';

  @override
  String get authInvalidEmail => 'The email address is invalid.';

  @override
  String get authUserDisabled => 'This account has been disabled.';

  @override
  String get authUserNotFound => 'No account was found for this email.';

  @override
  String get authWrongPassword => 'The password is incorrect.';

  @override
  String get authEmailAlreadyInUse => 'This email is already registered.';

  @override
  String get authWeakPassword => 'Please choose a stronger password.';

  @override
  String get authGeneralError => 'Something went wrong. Please try again.';

  @override
  String get googleSignInAction => 'Continue with Google';

  @override
  String get googleSignInError => 'Google Sign-In failed. Please try again.';

  @override
  String get googleSignInCancelled => 'Google Sign-In was cancelled.';

  @override
  String get orDivider => 'or';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileEmptyState => 'Your profile is not available yet.';

  @override
  String get profileLoadError => 'Unable to load your profile';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get saveProfileAction => 'Save profile';

  @override
  String get notAuthenticatedError => 'You are not logged in.';

  @override
  String get profileSaveError => 'Profile could not be saved.';

  @override
  String get countryCodeLabel => 'Country';

  @override
  String get cityLabel => 'City';

  @override
  String get countryLabel => 'Country';

  @override
  String get locationLabel => 'Location';

  @override
  String get locationSearchHint => 'Search for city or postal code';

  @override
  String get locationSearchAction => 'Select location';

  @override
  String get languageLabel => 'Language';

  @override
  String get experienceLabel => 'Experience';

  @override
  String get bioLabel => 'About you';

  @override
  String get countryCodeValidationMessage =>
      'Country codes must be 2 letters, for example DE or US.';

  @override
  String get bioValidationMessage => 'The bio must not exceed 300 characters.';

  @override
  String get displayNameUniqueError =>
      'This display name is already taken. Please choose another.';

  @override
  String get avatarLabel => 'Profile picture';

  @override
  String get avatarChangeAction => 'Change photo';

  @override
  String get avatarRemoveAction => 'Remove photo';

  @override
  String get avatarCameraAction => 'Take photo';

  @override
  String get avatarGalleryAction => 'Choose from gallery';

  @override
  String get avatarLoading => 'Uploading photo...';

  @override
  String get avatarError => 'Failed to upload photo. Please try again.';

  @override
  String get avatarFormatError => 'Only JPG, PNG, and WebP images are allowed.';

  @override
  String get avatarSizeError => 'Image must be smaller than 5 MB.';

  @override
  String get logoutAction => 'Log out';

  @override
  String get communitiesTitle => 'Communities';

  @override
  String get createCommunityAction => 'Create community';

  @override
  String get join => 'Join';

  @override
  String get leave => 'Leave';

  @override
  String get joinedCommunity => 'Joined';

  @override
  String get leftCommunity => 'Left';

  @override
  String get joinCommunityError => 'Failed to join community';

  @override
  String get leaveCommunityError => 'Failed to leave community';

  @override
  String get leaveCommunityConfirm => 'Leave community?';

  @override
  String leaveCommunityConfirmMessage(Object communityName) {
    return 'Are you sure you want to leave $communityName?';
  }

  @override
  String get communitiesEmptyState => 'No communities yet. Create or join one!';

  @override
  String get members => 'members';

  @override
  String get communityTypeSport => 'Sport';

  @override
  String get communityTypeRegion => 'Region';

  @override
  String get communityTypeCustom => 'Custom';

  @override
  String get communityNameLabel => 'Community name';

  @override
  String get communityDescriptionLabel => 'Description';

  @override
  String get communityTypeLabel => 'Type';

  @override
  String get communitySportLabel => 'Sport';

  @override
  String get communityRegionLabel => 'Region';

  @override
  String get communityCountryLabel => 'Country';

  @override
  String get communityCityLabel => 'City';

  @override
  String get communityIsPublicLabel => 'Public community';

  @override
  String get communityCreateAction => 'Create';

  @override
  String get communityCreated => 'Community created';

  @override
  String get communityCreateError => 'Failed to create community';

  @override
  String get requiredField => 'This field is required';

  @override
  String get nameTooShort => 'Name must be at least 3 characters';

  @override
  String get searchHint => 'Search...';

  @override
  String get cancel => 'Cancel';

  @override
  String get roleLabel => 'Role';

  @override
  String get roleUser => 'User';

  @override
  String get roleTeamAdmin => 'Team Admin';

  @override
  String get roleCommunityAdmin => 'Community Admin';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get userRoleLabel => 'User Role';

  @override
  String get assignRoleAction => 'Assign role';

  @override
  String get roleUpdated => 'Role updated';

  @override
  String get roleUpdateError => 'Failed to update role';

  @override
  String get insufficientPermissions => 'Insufficient permissions';

  @override
  String get adminManagementTitle => 'Admin Management';

  @override
  String get noUsersWithRole => 'No users with role';

  @override
  String get editAction => 'Edit';

  @override
  String get communityUpdated => 'Community updated';

  @override
  String get retryAction => 'Retry';

  @override
  String get teamTabInfo => 'Info';

  @override
  String get teamTabTraining => 'Training';

  @override
  String get teamTabMembers => 'Members';

  @override
  String get teamTabMessages => 'Messages';

  @override
  String get teamInfoTitle => 'Team information';

  @override
  String get teamTrainingTitle => 'Training times';

  @override
  String get teamTrainingAddTitle => 'Add training time';

  @override
  String get teamTrainingEditTitle => 'Edit training time';

  @override
  String get teamTrainingAddAction => 'Add training';

  @override
  String get teamTrainingEmptyState => 'No training times yet.';

  @override
  String get teamTrainingDayLabel => 'Day';

  @override
  String get teamTrainingToLabel => 'to';

  @override
  String get teamTrainingLocationLabel => 'Location';

  @override
  String get teamTrainingNotesLabel => 'Notes';

  @override
  String get teamTrainingDeleteTitle => 'Delete training?';

  @override
  String get teamTrainingDeleteContent =>
      'This will permanently delete this training time.';

  @override
  String get teamMembersTitle => 'Team members';

  @override
  String get teamMemberAddTitle => 'Add member';

  @override
  String get teamMemberAddAction => 'Add member';

  @override
  String get teamMemberEmailLabel => 'Email';

  @override
  String get teamMemberRoleLabel => 'Role';

  @override
  String get teamMembersEmptyState => 'No members yet.';

  @override
  String get teamMemberRemoveTitle => 'Remove member?';

  @override
  String get teamMemberRemoveContent =>
      'Are you sure you want to remove this member?';

  @override
  String get teamMemberRemoveAction => 'Remove';

  @override
  String get teamMessagePlaceholder => 'Write a message...';

  @override
  String get teamMessageEditTitle => 'Edit message';

  @override
  String get teamMessageEditLabel => 'Message';

  @override
  String get teamMessageDeleteTitle => 'Delete message?';

  @override
  String get teamMessageDeleteContent =>
      'This will permanently delete this message.';

  @override
  String get teamMessageEditedLabel => 'edited';

  @override
  String get teamCityLabel => 'City';

  @override
  String get teamCountryLabel => 'Country';

  @override
  String get teamTypeTeam => 'Team';

  @override
  String get teamTypeClub => 'Club';

  @override
  String teamCountryLoadError(Object error) {
    return 'Error loading countries: $error';
  }

  @override
  String get teamNoCountriesFound => 'No countries found';

  @override
  String get teamMessageSendAction => 'Send';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get saveAction => 'Save';

  @override
  String get deleteAction => 'Delete';

  @override
  String get inviteAction => 'Invite';

  @override
  String get removeAction => 'Remove';

  @override
  String get profileInterestsLabel => 'Interests';

  @override
  String get profileInterestsHint => 'Select your interests';

  @override
  String get profileInterestsSave => 'Save interests';

  @override
  String get profileInterestsSaving => 'Saving…';

  @override
  String get profileInterestsError =>
      'Failed to save interests. Please try again.';

  @override
  String get profileInterestsSuccess => 'Interests saved.';
}
